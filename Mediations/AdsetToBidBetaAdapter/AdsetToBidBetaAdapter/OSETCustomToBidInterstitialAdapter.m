//
//  OSETCustomToBidInterstitialAdapter.m
//
//

#import "OSETCustomToBidInterstitialAdapter.h"

#import <WindFoundation/WindFoundation.h>
#import <OSETSDK/OSETSDK.h>
#import "OSETToBidBiddingHelper.h"

@interface OSETCustomToBidInterstitialAdapter ()<OSETInterstitialAdDelegate>
@property (nonatomic, weak) id<AWMCustomInterstitialAdapterBridge> bridge;
@property (atomic, strong) OSETInterstitialAd *interstitialAd;
/// 销毁或新加载使尚在主队列排队的加载与展示失效。
@property (atomic, strong) NSObject *operationToken;
@property (nonatomic, assign) BOOL showing;
@end

@implementation OSETCustomToBidInterstitialAdapter
- (instancetype)initWithBridge:(id<AWMCustomInterstitialAdapterBridge>)bridge {
    self = [super init];
    if (self) {
        _bridge = bridge;
    }
    return self;
}
- (BOOL)mediatedAdStatus {
    return self.interstitialAd.isAdValid;
}

- (void)didReceiveBidResult:(AWMMediaBidResult *)result {
    OSETToBidReportBidResult(self.interstitialAd, result);
}
- (void)destory {
    NSObject *token = [NSObject new];
    self.operationToken = token;
    if (!NSThread.isMainThread) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (self.operationToken == token) [self removeInterstitialAd];
        });
        return;
    }
    if (self.operationToken == token) [self removeInterstitialAd];
}
- (void)removeInterstitialAd {
    self.showing = NO;
    self.interstitialAd.delegate = nil;
    self.interstitialAd = nil;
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
    NSString *osetSlotId = OSETToBidSlotID(parameter);
    self.interstitialAd.delegate = nil;
    self.interstitialAd = nil;
    if (!osetSlotId) {
        [self.bridge interstitialAd:self didLoadFailWithError:OSETToBidMissingSlotError() ext:@{}];
        return;
    }
    self.interstitialAd = [[OSETInterstitialAd alloc] initWithSlotId:osetSlotId];
    self.interstitialAd.delegate = self;
    [self.interstitialAd loadInterstitialAdData];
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
    if (!self.showing && self.interstitialAd.isAdValid && validController) {
        self.showing = YES;
        [self.interstitialAd showInterstitialFromRootViewController:viewController];
    } else {
        NSError *error = [NSError errorWithDomain:@"OSETToBidAdapter" code:200014
            userInfo:@{NSLocalizedDescriptionKey: @"广告未就绪或已失效"}];
        if (!validController) error = [NSError errorWithDomain:@"OSETToBidAdapter" code:200006
            userInfo:@{NSLocalizedDescriptionKey: @"展示控制器为空"}];
        [self.bridge interstitialAdDidShowFailed:self error:error];
    }
}
- (void)interstitialDidReceiveSuccess:(nonnull id)interstitialAd slotId:(nonnull NSString *)slotId {
    if (interstitialAd != self.interstitialAd) return;
    NSObject *operation = self.operationToken;
    NSString *price = [NSString stringWithFormat:@"%ld",(long)self.interstitialAd.eCPM];
    [self.bridge interstitialAd:self didAdServerResponseWithExt:@{
        WindMillConstant.ECPM : price
    }];
    if (self.operationToken != operation || interstitialAd != self.interstitialAd) return;
    [self.bridge interstitialAdDidLoad:self];
}

- (void)interstitialLoadToFailed:(nonnull id)interstitialAd error:(nonnull NSError *)error {
    if (interstitialAd != self.interstitialAd) return;
    if (self.showing) {
        [self.bridge interstitialAdDidShowFailed:self error:error];
    } else {
        [self.bridge interstitialAd:self didLoadFailWithError:error ext:@{}];
    }
}

- (void)interstitialDidClick:(nonnull id)interstitialAd {
    if (interstitialAd != self.interstitialAd) return;
    [self.bridge interstitialAdDidClick:self];
}

- (void)interstitialDidClose:(nonnull id)interstitialAd {
    if (interstitialAd != self.interstitialAd) return;
    self.showing = NO;
    [self.bridge interstitialAdDidClose:self];
}
- (void)interstitialExposured:(id)interstitialAd{
    if (interstitialAd != self.interstitialAd) return;
    [self.bridge interstitialAdDidVisible:self];
}
@end
