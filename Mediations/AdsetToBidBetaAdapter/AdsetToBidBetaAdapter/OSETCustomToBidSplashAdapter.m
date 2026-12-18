//
//  OSETCustomToBidSplashAdapter.m
//
//

#import "OSETCustomToBidSplashAdapter.h"

#import <WindFoundation/WindFoundation.h>
#import <OSETSDK/OSETSDK.h>
#import "OSETToBidBiddingHelper.h"

@protocol OSETToBidSplashDismissing <NSObject>
- (void)interceptSplashadView;
@end

static UIView *OSETToBidSplashBottomView(AWMParameter *parameter) {
    id extra = [parameter isKindOfClass:AWMParameter.class] ? parameter.extra : nil;
    id view = [extra isKindOfClass:NSDictionary.class] ? extra[WindMillConstant.BottomView] : nil;
    return [view isKindOfClass:UIView.class] && ![view isKindOfClass:UIWindow.class] ? view : nil;
}

@interface OSETCustomToBidSplashAdapter ()<OSETSplashAdDelegate>
@property (nonatomic, weak) id<AWMCustomSplashAdapterBridge> bridge;
@property (atomic, strong) OSETSplashAd *splashAd;
@property (nonatomic, assign) BOOL isReady;
/// 销毁或新加载使尚在主队列排队的加载与展示失效。
@property (atomic, strong) NSObject *operationToken;
@end

@implementation OSETCustomToBidSplashAdapter
- (instancetype)initWithBridge:(id<AWMCustomSplashAdapterBridge>)bridge {
    self = [super init];
    if (self) {
        _bridge = bridge;
    }
    return self;
}
- (BOOL)mediatedAdStatus {
    return self.isReady && self.splashAd.isAdValid;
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
    [self removeSplashAdView];
    NSString *slotId = OSETToBidSlotID(parameter);
    if (!slotId) {
        [self.bridge splashAd:self didLoadFailWithError:OSETToBidMissingSlotError() ext:nil];
        return;
    }
    UIWindow *loadWindow = [self bridgeWindow] ?: OSETToBidForegroundWindow();
    self.splashAd = [[OSETSplashAd alloc] initWithSlotId:slotId window:loadWindow bottomView:OSETToBidSplashBottomView(parameter)];
    self.splashAd.delegate = self;
    [self.splashAd loadSplashAd];
}
- (UIWindow *)bridgeWindow {
    id host = [self.bridge viewControllerForPresentingModalView];
    return [host isKindOfClass:UIViewController.class] ? ((UIViewController *)host).view.window : nil;
}

- (void)showSplashAdInWindow:(UIWindow *)window parameter:(AWMParameter *)parameter {
    if (!NSThread.isMainThread) {
        NSObject *token = self.operationToken;
        dispatch_async(dispatch_get_main_queue(), ^{
            if (self.operationToken == token) [self showSplashAdInWindow:window parameter:parameter];
        });
        return;
    }
    UIWindow *targetWindow = [window isKindOfClass:UIWindow.class] ? window : ([self bridgeWindow] ?: OSETToBidForegroundWindow());
    BOOL ready = self.mediatedAdStatus;
    if (!ready || !targetWindow.rootViewController) {
        NSString *message = !ready ? @"开屏广告未就绪或已失效" : @"开屏展示窗口不可用";
        NSError *error = [NSError errorWithDomain:@"OSETToBidAdapter" code:70002
                                         userInfo:@{NSLocalizedDescriptionKey: message}];
        [self.bridge splashAdDidShowFailed:self error:error];
        return;
    }
    [self.splashAd showSplashAdWithWindow:targetWindow bottomView:OSETToBidSplashBottomView(parameter)];
}
- (void)didReceiveBidResult:(AWMMediaBidResult *)result {
    OSETToBidReportBidResult(self.splashAd, result);
}
- (void)destory {
    NSObject *token = [NSObject new];
    self.operationToken = token;
    if (!NSThread.isMainThread) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (self.operationToken == token) [self removeSplashAdView];
        });
        return;
    }
    if (self.operationToken == token) [self removeSplashAdView];
}
- (void)removeSplashAdView {
    self.isReady = NO;
    OSETSplashAd *ad = self.splashAd;
    ad.delegate = nil;
    self.splashAd = nil;
    if ([ad respondsToSelector:@selector(interceptSplashadView)]) {
        [(id<OSETToBidSplashDismissing>)ad interceptSplashadView];
    }
}
#pragma mark - OSETSplashAdDelegate

- (void)splashDidReceiveSuccess:(id)splashAd slotId:(NSString *)slotId{
    if (splashAd != self.splashAd) return;
    NSObject *operation = self.operationToken;
    NSString *price = [NSString stringWithFormat:@"%ld",(long)self.splashAd.eCPM];
    [self.bridge splashAd:self didAdServerResponseWithExt:@{
        WindMillConstant.ECPM : price
    }];
    if (self.operationToken != operation || splashAd != self.splashAd) return;
    self.isReady = YES;
    [self.bridge splashAdDidLoad:self];
}

- (void)splashLoadToFailed:(id)splashAd error:(NSError *)error{
    if (splashAd != self.splashAd) return;
    self.isReady = NO;
    [self.bridge splashAd:self didLoadFailWithError:error ext:nil];
}

- (void)splashDidClick:(id)splashAd{
    if (splashAd != self.splashAd) return;
    [self.bridge splashAdDidClick:self];
}

- (void)splashDidClose:(id)splashAd{
    if (splashAd != self.splashAd) return;
    self.isReady = NO;
    self.splashAd.delegate = nil;
    self.splashAd = nil;
    [self.bridge splashAdDidClose:self];

}
- (void)splashAdExposured:(id)splashAd{
    if (splashAd != self.splashAd) return;
    [self.bridge splashAdWillVisible:self];
}
- (void)splashAdExposuredToFailed:(id)splashAd error:(NSError *)error {
    if (splashAd != self.splashAd) return;
    self.isReady = NO;
    [self.bridge splashAdDidShowFailed:self error:error];
}
- (void)splashWillClose:(id)splashAd{
    if (splashAd != self.splashAd) return;
}

@end
