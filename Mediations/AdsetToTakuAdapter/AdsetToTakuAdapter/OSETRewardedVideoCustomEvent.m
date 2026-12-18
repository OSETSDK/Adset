//
//  OSETRewardedVideoCustomEvent.m
//
//

#import "OSETRewardedVideoCustomEvent.h"

@interface OSETRewardedVideoCustomEvent ()
/// 本轮已加载的广告，用于过滤其他轮次的迟到回调。
@property (nonatomic, weak) OSETRewardVideoAd *currentAd;
/// 已成功加载，后续失败属于展示阶段。
@property (nonatomic, assign) BOOL loadSucceeded;
/// 当前广告已向平台报告曝光。
@property (nonatomic, assign) BOOL exposureReported;
/// 当前播放周期已报告开始，完成或失败后允许下一周期。
@property (nonatomic, assign) BOOL playbackStarted;
/// 当前展示已关闭，仍允许本广告的迟到验奖结果。
@property (nonatomic, assign) BOOL closed;
@end

@implementation OSETRewardedVideoCustomEvent

- (void)rewardVideoDidReceiveSuccess:(nonnull id)rewardVideoAd slotId:(nonnull NSString *)slotId {
    if (self.closed || self.loadSucceeded) return;
    self.currentAd = rewardVideoAd;
    self.loadSucceeded = YES;
    NSDictionary * extraDic;
    if([rewardVideoAd isKindOfClass:[OSETRewardVideoAd class]]){
        OSETRewardVideoAd * r = rewardVideoAd;
        extraDic = [OSETCustomBaseAdapter getC2SInfo:r.eCPM];
    }else{
        extraDic = [OSETCustomBaseAdapter getC2SInfo:0];
    }
    [self.adStatusBridge atOnRewardedAdLoadedExtra:extraDic];

}

- (void)rewardVideoLoadToFailed:(nonnull id)rewardVideoAd error:(nonnull NSError *)error {
    if (self.closed || (self.currentAd && rewardVideoAd != self.currentAd)) return;
    if (self.loadSucceeded) {
        [self.adStatusBridge atOnAdShowFailed:error extra:nil];
    } else {
        [self.adStatusBridge atOnAdLoadFailed:error adExtra:nil];
    }
}

- (void)rewardVideoDidClick:(nonnull id)rewardVideoAd {
    [self.adStatusBridge atOnAdClick:nil];

}

- (void)rewardVideoDidClose:(OSETRewardVideoAd *)rewardVideoAd checkString:(NSString *)checkString {
    if (rewardVideoAd != self.currentAd || self.closed) return;
    self.closed = YES;
    [self.adStatusBridge atOnAdClosed:nil];
}
//激励视频播放结束
- (void)rewardVideoPlayEnd:(OSETRewardVideoAd *)rewardVideoAd checkString:(NSString *)checkString {
    if (rewardVideoAd != self.currentAd || self.closed) return;
    self.playbackStarted = NO;
    // 视频播放完成回调
    [self.adStatusBridge atOnAdVideoEnd:nil];
}

// 曝光与播放是独立事件，曝光不补造播放开始。
- (void)rewardVideoDidExposured:(OSETRewardVideoAd *)rewardVideoAd {
    if (rewardVideoAd != self.currentAd || self.closed || self.exposureReported) return;
    self.exposureReported = YES;
    [self.adStatusBridge atOnAdShow:nil];
}

- (void)rewardVideoPlayStart:(OSETRewardVideoAd *)rewardVideoAd checkString:(NSString *)checkString {
    if (rewardVideoAd != self.currentAd || self.closed || self.playbackStarted) return;
    self.playbackStarted = YES;
    [self.adStatusBridge atOnAdVideoStart:nil];
}
//激励视频奖励
- (void)rewardVideoOnReward:(OSETRewardVideoAd *)rewardVideoAd checkString:(NSString *)checkString {
    if (rewardVideoAd != self.currentAd) return;
    if (!rewardVideoAd.verify) {
        NSMutableDictionary *extra = [NSMutableDictionary dictionaryWithDictionary:rewardVideoAd.rewardExtra ?: @{}];
        extra[@"verify"] = @NO;
        extra[@"reward_type"] = @(rewardVideoAd.rewardType);
        [self.adStatusBridge atOnRewardedVideoAdRewardedFailWithExtra:extra];
        return;
    }
    [self.adStatusBridge atOnRewardedVideoAdRewarded];
}

//激励视频播放出错
- (void)rewardVideoPlayError:(id)rewardVideoAd error:(NSError *)error{
    if (rewardVideoAd != self.currentAd || self.closed) return;
    // 展示前校验失败也走此回调，只有已开始播放的周期按播放失败通知。
    if (self.playbackStarted) {
        self.playbackStarted = NO;
        [self.adStatusBridge atOnAdDidFailToPlayVideo:error extra:nil];
        return;
    }
    [self.adStatusBridge atOnAdShowFailed:error extra:nil];
}
@end
