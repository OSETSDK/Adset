//
//  RewardVideoViewController.m
//  YhsADSProject
//
//  Created by 熊俊 on 2019/11/8.
//  Copyright © 2019 熊俊. All rights reserved.
//

#import "RewardVideoViewController.h"
#import <Adset/OSETSDK.h>

@interface RewardVideoViewController ()<OSETRewardVideoAdDelegate>

@end

@implementation RewardVideoViewController

// MARK: - life cycle

- (void)viewDidLoad {
    [super viewDidLoad];
    self.playActionTitle = @"展示广告";
    self.supportsPlayAction = YES;
}

- (BOOL)shouldAutorotate {
    return NO;
}

- (void)dealloc {
    NSLog(@"oset:dealloc %@", self);
}

// MARK: - override

- (OSETBaseAd *)makeAdInstance {
    OSETRewardVideoAd *ad = [[OSETRewardVideoAd alloc] initWithSlotId:self.slotId withUserId:@"adset-demo-user"];
    self.rewardVideoAd = ad;
    ad.delegate = self;
    return ad;
}

- (void)normalLoadAd:(OSETBaseAd *)ad {
    [(OSETRewardVideoAd *)ad loadRewardAdData];
}

- (void)playAd {
    if (![self.rewardVideoAd isAdValid]) {
        [self logFailure:@"广告不可用，请先请求广告"];
        return;
    }
    [self.rewardVideoAd showRewardFromRootViewController:self];
}

// MARK: - delegate
// MARK: OSETRewardVideoAdDelegate

- (void)rewardVideoDidReceiveSuccess:(OSETRewardVideoAd *)rewardVideoAd slotId:(NSString *)slotId {
    NSLog(@"oset:rewardVideoDidReceiveSuccess  %i", self.rewardVideoAd.isAdValid);
    [self logSuccess:@"请求成功 slotId=%@ eCPM=%ld", slotId, (long)self.rewardVideoAd.eCPM];
}

- (void)rewardVideoLoadToFailed:(OSETRewardVideoAd *)rewardVideoAd error:(NSError *)error {
    NSLog(@"oset:rewardVideoLoadToFailed加载失败%@", error.localizedDescription);
    [self logFailure:@"请求失败 %@", error.localizedDescription];
}

- (void)rewardVideoDidExposured:(OSETRewardVideoAd *)rewardVideoAd {
    NSLog(@"oset:rewardVideoDidExposured");
    [self logEvent:@"曝光"];
}

- (void)rewardVideoDidClick:(OSETRewardVideoAd *)rewardVideoAd {
    NSLog(@"oset:点击%@", rewardVideoAd);
    [self logEvent:@"点击 eCPM=%ld", (long)self.rewardVideoAd.eCPM];
}

- (void)rewardVideoDidClose:(OSETRewardVideoAd *)rewardVideoAd checkString:(NSString *)checkString {
    NSLog(@"oset:关闭");
    [self logInfo:@"关闭"];
}

- (void)rewardVideoPlayStart:(OSETRewardVideoAd *)rewardVideoAd checkString:(NSString *)checkString {
    NSLog(@"oset:rewardVideoPlayStart");
    [self logInfo:@"开始播放"];
}

- (void)rewardVideoPlayEnd:(OSETRewardVideoAd *)rewardVideoAd checkString:(NSString *)checkString {
    NSLog(@"oset://激励视频播放结束");
    [self logInfo:@"播放结束"];
}

- (void)rewardVideoPlayError:(OSETRewardVideoAd *)rewardVideoAd error:(NSError *)error {
    NSLog(@"激励视频rewardVideoPlayError %@", error);
    [self logFailure:@"播放出错 %@", error.localizedDescription];
}

- (void)rewardVideoOnReward:(OSETRewardVideoAd *)rewardVideoAd checkString:(NSString *)checkString {
    NSLog(@"oset:rewardVideoOnReward");
    [self logInfo:@"奖励结果 verify=%@ rewardType=%ld extra=%@", rewardVideoAd.verify ? @"YES" : @"NO", (long)rewardVideoAd.rewardType, rewardVideoAd.rewardExtra];
}



@end
