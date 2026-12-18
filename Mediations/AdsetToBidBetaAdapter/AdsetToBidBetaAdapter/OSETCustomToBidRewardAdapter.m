//
//  OSETCustomToBidRewardAdapter.m
//
//

#import "OSETCustomToBidRewardAdapter.h"

#import <WindFoundation/WindFoundation.h>
#import <OSETSDK/OSETSDK.h>
#import "OSETToBidBiddingHelper.h"

NSNotificationName const OSETToBidRewardVerificationDidFailNotification = @"OSETToBidRewardVerificationDidFailNotification";

/** 奖励扩展能力声明，用于兼容尚未公开该属性的旧版ToBid头文件。 */
@protocol OSETToBidRewardInfoMetadata <NSObject>
- (void)setExtraInfo:(NSDictionary<NSString *, id> *)extraInfo;
@end

/** 验奖失败能力声明；调用前仍检查当前平台是否支持。 */
@protocol OSETToBidRewardFailureBridge <NSObject>
- (void)rewardedVideoAd:(id<AWMCustomAdapter>)adapter didRewardFailWithError:(nullable NSError *)error;
@end

@interface OSETCustomToBidRewardAdapter ()<OSETRewardVideoAdDelegate>
@property (nonatomic, weak) id<AWMCustomRewardedVideoAdapterBridge> bridge;
@property (atomic, strong) OSETRewardVideoAd *rewardAd;
/// 销毁或新加载使尚在主队列排队的加载与展示失效。
@property (atomic, strong) NSObject *operationToken;
@property (nonatomic, assign) BOOL showing;
/// 当前广告已向平台报告曝光。
@property (nonatomic, assign) BOOL exposureReported;
/// 当前展示已关闭，忽略迟到的曝光和重复关闭。
@property (nonatomic, assign) BOOL closed;
@end

@implementation OSETCustomToBidRewardAdapter
- (instancetype)initWithBridge:(id<AWMCustomRewardedVideoAdapterBridge>)bridge {
    self = [super init];
    if (self) {
        _bridge = bridge;
    }
    return self;
}
- (BOOL)mediatedAdStatus {
    return self.rewardAd.isAdValid;
}
- (void)loadAdWithPlacementId:(NSString *)placementId parameter:(AWMParameter *)parameter {
    NSObject *token = [NSObject new];
    self.operationToken = token;
    if (!NSThread.isMainThread) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (self.operationToken == token) [self loadAdOnMainWithParameter:parameter];
        });
        return;
    }
    if (self.operationToken == token) [self loadAdOnMainWithParameter:parameter];
}

- (void)loadAdOnMainWithParameter:(AWMParameter *)parameter {
    self.showing = NO;
    self.exposureReported = NO;
    self.closed = NO;
    WindMillAdRequest *request = [self.bridge adRequest];
    NSString *osetSlotId = OSETToBidSlotID(parameter);
    id requestUserId = [request isKindOfClass:WindMillAdRequest.class] ? request.userId : nil;
    NSString *userId = [requestUserId isKindOfClass:NSString.class] ? requestUserId : @"";
    self.rewardAd.delegate = nil;
    self.rewardAd = nil;
    if (!osetSlotId) {
        [self.bridge rewardedVideoAd:self didLoadFailWithError:OSETToBidMissingSlotError() ext:nil];
        return;
    }
    self.rewardAd = [[OSETRewardVideoAd alloc] initWithSlotId:osetSlotId withUserId:userId];
    self.rewardAd.delegate = self;
    [self.rewardAd loadRewardAdData];

}

/// 展示广告的方法
/// @param viewController 控制器对象
/// @param parameter 展示广告的参数，由ToBid接入媒体配置
- (void)showAdFromRootViewController:(UIViewController *)viewController parameter:(AWMParameter *)parameter {
    if (!NSThread.isMainThread) {
        NSObject *token = self.operationToken;
        dispatch_async(dispatch_get_main_queue(), ^{
            if (self.operationToken == token) [self showAdFromRootViewController:viewController parameter:parameter];
        });
        return;
    }
    BOOL validController = [viewController isKindOfClass:UIViewController.class];
    if (!self.showing && self.rewardAd.isAdValid && validController) {
        self.showing = YES;
        [self.rewardAd showRewardFromRootViewController:viewController];
    } else {
        NSError *error = [NSError errorWithDomain:@"OSETToBidAdapter" code:200014
            userInfo:@{NSLocalizedDescriptionKey: @"广告未就绪或已失效"}];
        if (!validController) error = [NSError errorWithDomain:@"OSETToBidAdapter" code:200006
            userInfo:@{NSLocalizedDescriptionKey: @"展示控制器为空"}];
        [self.bridge rewardedVideoAdDidShowFailed:self error:error];
    }
}

- (void)didReceiveBidResult:(AWMMediaBidResult *)result {
    OSETToBidReportBidResult(self.rewardAd, result);
}
- (void)destory {
    NSObject *token = [NSObject new];
    self.operationToken = token;
    if (!NSThread.isMainThread) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (self.operationToken == token) [self removeRewardAd];
        });
        return;
    }
    if (self.operationToken == token) [self removeRewardAd];
}
- (void)removeRewardAd {
    self.showing = NO;
    self.rewardAd.delegate = nil;
    self.rewardAd = nil;
}

- (void)rewardVideoDidReceiveSuccess:(nonnull id)rewardVideoAd slotId:(nonnull NSString *)slotId {
    if (rewardVideoAd != self.rewardAd) return;
    NSObject *operation = self.operationToken;
    NSString *price = [NSString stringWithFormat:@"%ld",(long)self.rewardAd.eCPM];
    [self.bridge rewardedVideoAd:self didAdServerResponseWithExt:@{
        WindMillConstant.ECPM : price
    }];
    if (self.operationToken != operation || rewardVideoAd != self.rewardAd) return;
    [self.bridge rewardedVideoAdDidLoad:self];
}

- (void)rewardVideoLoadToFailed:(nonnull id)rewardVideoAd error:(nonnull NSError *)error {
    if (rewardVideoAd != self.rewardAd) return;
    if (self.showing) {
        [self.bridge rewardedVideoAdDidShowFailed:self error:error];
    } else {
        [self.bridge rewardedVideoAd:self didLoadFailWithError:error ext:nil];
    }
}

- (void)rewardVideoDidClick:(nonnull id)rewardVideoAd {
    if (rewardVideoAd != self.rewardAd) return;
    [self.bridge rewardedVideoAdDidClick:self];
}
/// 激励视频关闭
- (void)rewardVideoDidClose:(OSETRewardVideoAd *)rewardVideoAd checkString:(NSString *)checkString {
    if (rewardVideoAd != self.rewardAd || self.closed) return;
    self.closed = YES;
    self.showing = NO;
    [self.bridge rewardedVideoAdDidClose:self];
}
//激励视频播放结束
- (void)rewardVideoPlayEnd:(OSETRewardVideoAd *)rewardVideoAd checkString:(NSString *)checkString {
    if (rewardVideoAd != self.rewardAd) return;
    [self.bridge rewardedVideoAd:self didPlayFinishWithError:nil];

}
//激励视频播放出错
- (void)rewardVideoPlayError:(id)rewardVideoAd error:(NSError *)error{
    if (rewardVideoAd != self.rewardAd) return;
    [self.bridge rewardedVideoAd:self didPlayFinishWithError:error];
}
// 平台的可见回调对应曝光，不能依赖厂商另行提供播放开始。
- (void)rewardVideoDidExposured:(OSETRewardVideoAd *)rewardVideoAd {
    if (rewardVideoAd != self.rewardAd || self.closed || self.exposureReported) return;
    self.exposureReported = YES;
    [self.bridge rewardedVideoAdDidVisible:self];
}
/** 按平台支持的接口转发验奖结果和奖励扩展。 */
- (void)rewardVideoOnReward:(OSETRewardVideoAd *)rewardVideoAd checkString:(NSString *)checkString {
    if (!rewardVideoAd || rewardVideoAd != self.rewardAd) return;
    id<AWMCustomRewardedVideoAdapterBridge> bridge = self.bridge;
    id rewardExtra = rewardVideoAd.rewardExtra;
    NSMutableDictionary *extra = [rewardExtra isKindOfClass:NSDictionary.class] ? [rewardExtra mutableCopy] : [NSMutableDictionary new];
    extra[@"reward_type"] = @(rewardVideoAd.rewardType);
    extra[@"verify"] = @(rewardVideoAd.verify);
    if (!rewardVideoAd.verify) {
        NSString *message = [extra[@"server_msg"] isKindOfClass:NSString.class] ? extra[@"server_msg"] : nil;
        NSMutableDictionary *userInfo = [extra mutableCopy];
        userInfo[NSLocalizedDescriptionKey] = message.length ? message : @"奖励校验失败";
        NSError *error = [NSError errorWithDomain:@"OSETToBidAdapter" code:-1 userInfo:userInfo];
        if ([(id<NSObject>)bridge respondsToSelector:@selector(rewardedVideoAd:didRewardFailWithError:)]) {
            [(id<OSETToBidRewardFailureBridge>)bridge rewardedVideoAd:self didRewardFailWithError:error];
        } else {
            // 保留旧平台的真实失败结果，宿主通过请求参数区分不同加载轮次。
            WindMillAdRequest *request = [[bridge adRequest] copy];
            [NSNotificationCenter.defaultCenter postNotificationName:OSETToBidRewardVerificationDidFailNotification
                                                             object:request userInfo:@{@"error": error}];
        }
        return;
    }
    WindMillRewardInfo *info = [[WindMillRewardInfo alloc] initWithIsCompeltedView:YES];
    info.userId = [extra[@"user_id"] isKindOfClass:NSString.class] ? extra[@"user_id"] : rewardVideoAd.userId;
    // 新版平台通过extraInfo承载渠道奖励字段，旧版没有此属性时保持可调用。
    if ([info respondsToSelector:@selector(setExtraInfo:)]) {
        [(id<OSETToBidRewardInfoMetadata>)info setExtraInfo:[extra copy]];
    }
    [bridge rewardedVideoAd:self didRewardSuccessWithInfo:info];
}

@end
