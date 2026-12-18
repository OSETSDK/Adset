#import "AdExampleViewController.h"
#import <OSETSDK/OSETSDK.h>

@interface RewardViewController () <OSETRewardVideoAdDelegate>
@property (nonatomic, strong) OSETRewardVideoAd *ad;
@property (nonatomic, copy) NSString *rewardResult;
@end

@implementation RewardViewController

+ (NSString *)formatName { return @"激励视频"; }
- (BOOL)needsUserID { return YES; }

- (void)loadAdWithSlotID:(NSString *)slotID {
    self.rewardResult = nil;
    self.ad = [[OSETRewardVideoAd alloc] initWithSlotId:slotID withUserId:self.userIDField.text];
    self.ad.delegate = self;
    [self.ad loadRewardAdData];
}

- (void)rewardVideoDidReceiveSuccess:(OSETRewardVideoAd *)ad slotId:(NSString *)slotID {
    if (ad != self.ad) return;
    if (!self.view.window || !ad.isAdValid) {
        self.ad = nil;
        [self finishWithMessage:@"激励视频当前不可展示，请重新加载"];
        return;
    }
    self.statusLabel.text = @"激励视频已加载";
    [ad showRewardFromRootViewController:self];
}

- (void)rewardVideoOnReward:(OSETRewardVideoAd *)ad checkString:(NSString *)checkString {
    if (ad != self.ad) return;
    // 示例只显示结果。实际业务在验奖通过后，按订单和校验串去重发奖。
    self.rewardResult = ad.verify ? @"验奖通过" : @"验奖未通过";
    self.statusLabel.text = self.rewardResult;
}

- (void)rewardVideoDidClose:(OSETRewardVideoAd *)ad checkString:(NSString *)checkString {
    if (ad != self.ad) return;
    self.ad = nil;
    [self finishWithMessage:self.rewardResult ?: @"激励视频已关闭，未收到奖励结果"];
}

- (void)rewardVideoLoadToFailed:(OSETRewardVideoAd *)ad error:(NSError *)error {
    if (ad != self.ad) return;
    self.ad = nil;
    [self finishWithMessage:error.localizedDescription];
}

- (void)rewardVideoPlayError:(OSETRewardVideoAd *)ad error:(NSError *)error {
    if (ad != self.ad) return;
    self.rewardResult = error.localizedDescription;
    [self finishWithMessage:self.rewardResult];
}

@end
