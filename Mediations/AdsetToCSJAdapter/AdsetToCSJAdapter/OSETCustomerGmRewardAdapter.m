//
//  OSETCustomerGmRewardAdapter.m
//
//  Copyright © 2025 bytedance. All rights reserved.
//

#import "OSETCustomerGmRewardAdapter.h"
#import "OSETGmAdapterSupport.h"

/** 仅透传奇点验奖支持的扁平 JSON 对象，保留原始字符串。 */
static NSString *OSETGmRewardMediaExtra(id value) {
    if (![value isKindOfClass:NSString.class] || ![value length]) return @"";
    NSData *data = [value dataUsingEncoding:NSUTF8StringEncoding];
    if (!data.length) return @"";
    id object = [NSJSONSerialization JSONObjectWithData:data options:0 error:NULL];
    if (![object isKindOfClass:NSDictionary.class]) return @"";
    for (id item in [object allValues]) {
        if ([item isKindOfClass:NSDictionary.class] || [item isKindOfClass:NSArray.class]) return @"";
    }
    return value;
}

@interface OSETCustomerGmRewardAdapter ()<OSETRewardVideoAdDelegate>
@property (nonatomic,strong) OSETRewardVideoAd *rewardVideoAd;
@property (nonatomic, assign) BOOL showing;
/// 展示启动失败后不再交付曝光，实际关闭事件仍独立转交。
@property (nonatomic, assign) BOOL showFailed;
/// 当前广告已向平台报告曝光。
@property (nonatomic, assign) BOOL exposureReported;
/// 当前展示已关闭，忽略迟到的曝光和重复关闭。
@property (nonatomic, assign) BOOL closed;

@property (nonatomic, weak) UIViewController *viewController;
@end
@implementation OSETCustomerGmRewardAdapter

- (BUMMediatedAdStatus)mediatedAdStatus {
    BUMMediatedAdStatus status = BUMMediatedAdStatusUnknown;
    status.valid = !self.showing && !self.closed && self.rewardVideoAd.isAdValid ? BUMMediatedAdStatusValueSure : BUMMediatedAdStatusValueDeny;
    return status;
}

- (void)loadRewardedVideoAdWithSlotID:(nonnull NSString *)slotID andParameter:(nonnull NSDictionary *)parameter {
    self.rewardVideoAd.delegate = nil;
    self.showing = NO;
    self.showFailed = NO;
    self.exposureReported = NO;
    self.closed = NO;
    NSDictionary *parameters = [parameter isKindOfClass:NSDictionary.class] ? parameter : nil;
    id value = parameters[BUMAdLoadingParamRVUserID];
    id name = parameters[BUMAdLoadingParamRVRewardName];
    id amount = parameters[BUMAdLoadingParamRVRewardAmount];
    NSString *userId = [value isKindOfClass:NSString.class] ? value : @"";
    self.rewardVideoAd = [[OSETRewardVideoAd alloc] initWithSlotId:slotID withUserId:userId];
    if ([name isKindOfClass:NSString.class]) self.rewardVideoAd.rewardName = name;
    if ([amount isKindOfClass:NSNumber.class]) self.rewardVideoAd.rewardAmount = MAX(0, [amount integerValue]);
    self.rewardVideoAd.mediaExtra = OSETGmRewardMediaExtra(parameters[BUMAdLoadingParamRVExtra]);
    self.rewardVideoAd.delegate = self;
    [self.rewardVideoAd loadRewardAdData];
}

- (BOOL)showAdFromRootViewController:(UIViewController * _Nonnull)viewController parameter:(nonnull NSDictionary *)parameter {
    // 主 SDK 下一次主队列调度时才开始展示，先拦截同一轮重复调用。
    if (self.showing || self.closed) return NO;
    self.viewController = viewController;
    if(self.rewardVideoAd && self.rewardVideoAd.isAdValid && viewController){
        self.showing = YES;
        [self.rewardVideoAd showRewardFromRootViewController:viewController];
        return YES;
    }else{
        NSError * error = [[NSError alloc]initWithDomain:@"广告未加载成功或已失效" code:72000 userInfo:@{NSLocalizedDescriptionKey:[NSString stringWithFormat:@"OSETBU"]}];
        [self.bridge rewardedVideoAdDidShowFailed:self error:error];
        return NO;
    }
}

- (void)didReceiveBidResult:(BUMMediaBidResult *)result {
    OSETGmReportBidResult(self.rewardVideoAd, result);
}
- (void)rewardVideoDidReceiveSuccess:(nonnull id)rewardVideoAd slotId:(nonnull NSString *)slotId {
    if (rewardVideoAd != self.rewardVideoAd) return;
    // 当前公开加载回调只保证可请求展示，视频预下载在该回调之后启动。
    [self.bridge rewardedVideoAd:self didLoadWithExt:OSETGmLoadingExt(self.rewardVideoAd.eCPM)];
}

- (void)rewardVideoLoadToFailed:(nonnull id)rewardVideoAd error:(nonnull NSError *)error {
    if (rewardVideoAd != self.rewardVideoAd || self.closed || self.showFailed) return;
    if (self.showing) {
        self.showFailed = YES;
        [self.bridge rewardedVideoAdDidShowFailed:self error:error];
    } else {
        [self.bridge rewardedVideoAd:self didLoadFailWithError:error ext:@{}];
    }
}

- (void)rewardVideoDidClick:(nonnull id)rewardVideoAd {
    if (rewardVideoAd != self.rewardVideoAd || self.closed || self.showFailed) return;
    [self.bridge rewardedVideoAdDidClick:self];
}

- (void)rewardVideoDidClose:(OSETRewardVideoAd *)rewardVideoAd checkString:(NSString *)checkString {
    if (rewardVideoAd != self.rewardVideoAd || self.closed) return;
    self.closed = YES;
    self.showing = NO;
    [self.bridge rewardedVideoAdDidClose:self];
}
//激励视频播放结束
- (void)rewardVideoPlayEnd:(OSETRewardVideoAd *)rewardVideoAd checkString:(NSString *)checkString {
    if (rewardVideoAd != self.rewardVideoAd || self.closed || self.showFailed) return;
    [self.bridge rewardedVideoAd:self didPlayFinishWithError:nil];
}

// 平台的可见回调对应曝光，不能依赖厂商另行提供播放开始。
- (void)rewardVideoDidExposured:(OSETRewardVideoAd *)rewardVideoAd {
    if (rewardVideoAd != self.rewardVideoAd || self.closed || self.showFailed || self.exposureReported) return;
    self.exposureReported = YES;
    [self.bridge rewardedVideoAdDidVisible:self];
}
//激励视频奖励
- (void)rewardVideoOnReward:(OSETRewardVideoAd *)rewardVideoAd checkString:(NSString *)checkString {
    if (rewardVideoAd != self.rewardVideoAd || self.closed || self.showFailed) return;
    [self.bridge rewardedVideoAd:self didServerRewardSuccessWithInfo:^(BUMAdapterRewardAdInfo * _Nonnull info) {
        info.rewardName = rewardVideoAd.rewardName;
        info.rewardAmount = rewardVideoAd.rewardAmount;
        info.verify = rewardVideoAd.verify;
    }];
}

//激励视频播放出错
- (void)rewardVideoPlayError:(id)rewardVideoAd error:(NSError *)error{
    if (rewardVideoAd != self.rewardVideoAd || self.closed || self.showFailed) return;
    if (self.showing && !self.exposureReported) {
        self.showFailed = YES;
        [self.bridge rewardedVideoAdDidShowFailed:self error:error];
        return;
    }
    [self.bridge rewardedVideoAd:self didPlayFinishWithError:error];
}
- (void)didClick {

}

- (void)dealloc {
    _rewardVideoAd.delegate = nil;
}

@end
