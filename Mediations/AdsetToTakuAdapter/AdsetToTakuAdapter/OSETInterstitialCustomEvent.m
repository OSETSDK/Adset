//
//  OSETInterstitialCustomEvent.m
//
//

#import "OSETInterstitialCustomEvent.h"

@interface OSETInterstitialCustomEvent ()
/// 本轮已加载的广告。
@property (nonatomic, weak) OSETInterstitialAd *currentAd;
/// 已成功加载，后续失败属于展示阶段。
@property (nonatomic, assign) BOOL loadSucceeded;
/// 当前展示已关闭。
@property (nonatomic, assign) BOOL closed;
@end

@implementation OSETInterstitialCustomEvent

- (void)interstitialDidReceiveSuccess:(nonnull id)interstitialAd slotId:(nonnull NSString *)slotId {
    if (self.closed || self.loadSucceeded) return;
    self.currentAd = interstitialAd;
    self.loadSucceeded = YES;
    NSDictionary * extraDic;
    if([interstitialAd isKindOfClass:[OSETInterstitialAd class]]){
        OSETInterstitialAd * i = interstitialAd;
        extraDic = [OSETCustomBaseAdapter getC2SInfo:i.eCPM];
    }else{
        extraDic = [OSETCustomBaseAdapter getC2SInfo:0];
    }
    [self.adStatusBridge atOnInterstitialAdLoadedExtra:extraDic];
}

- (void)interstitialLoadToFailed:(nonnull id)interstitialAd error:(nonnull NSError *)error {
    if (self.closed || (self.currentAd && interstitialAd != self.currentAd)) return;
    if (self.loadSucceeded) {
        [self.adStatusBridge atOnAdShowFailed:error extra:nil];
    } else {
        [self.adStatusBridge atOnAdLoadFailed:error adExtra:nil];
    }
}

- (void)interstitialDidClick:(nonnull id)interstitialAd {
    [self.adStatusBridge atOnAdClick:nil];
}

- (void)interstitialDidClose:(nonnull id)interstitialAd {
    if (interstitialAd != self.currentAd || self.closed) return;
    self.closed = YES;
    [self.adStatusBridge atOnAdClosed:nil];
}
- (void)interstitialCloseTarget:(id)interstitialAd {
    if (interstitialAd != self.currentAd || self.closed) return;
    [self.adStatusBridge atOnAdDetailClosed:nil];
}

- (void)interstitialExposured:(id)interstitialAd{
    [self.adStatusBridge atOnAdShow:nil];
}
@end
