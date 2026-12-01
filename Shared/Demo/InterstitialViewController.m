/**

 InterstitialViewController.m
 YhsADSProject

 Created by 熊俊 on 2019/11/8.
 Copyright © 2019 熊俊. All rights reserved.
 */

#import "InterstitialViewController.h"
#import <Adset/OSETSDK.h>

@interface InterstitialViewController ()<OSETInterstitialAdDelegate>
@end

@implementation InterstitialViewController

// MARK: - life cycle

- (void)viewDidLoad {
    [super viewDidLoad];
    self.playActionTitle = @"展示广告";
    self.supportsPlayAction = YES;
}

- (void)dealloc {
    NSLog(@"InterstitialViewController - dealloc");
}

// MARK: - override

- (OSETBaseAd *)makeAdInstance {
    OSETInterstitialAd *ad = [[OSETInterstitialAd alloc] initWithSlotId:self.slotId];
    self.interstitialAd = ad;
    ad.delegate = self;
    return ad;
}

- (void)normalLoadAd:(OSETBaseAd *)ad {
    [(OSETInterstitialAd *)ad loadInterstitialAdData];
}

- (void)playAd {
    if (![self.interstitialAd isAdValid]) {
        [self logFailure:@"广告不可用，请先请求广告"];
        return;
    }
    [self.interstitialAd showInterstitialFromRootViewController:self];
}

// MARK: - delegate
// MARK: OSETInterstitialAdDelegate

- (void)interstitialDidReceiveSuccess:(id)interstitialAd slotId:(NSString *)slotId {
    if (interstitialAd != self.interstitialAd) return;
    NSLog(@"加载成功");
    [self logSuccess:@"请求成功 slotId=%@ eCPM=%ld", slotId, (long)self.interstitialAd.eCPM];
}

- (void)interstitialLoadToFailed:(id)interstitialAd error:(NSError *)error {
    if (interstitialAd != self.interstitialAd) return;
    NSLog(@"加载失败%@", error);
    [self logFailure:@"请求失败 %@", error.localizedDescription];
}

- (void)interstitialExposured:(id)interstitialAd {
    NSLog(@"曝光");
    [self logEvent:@"曝光"];
}

- (void)interstitialDidClick:(id)interstitialAd {
    NSLog(@"点击");
    [self logEvent:@"点击"];
}

- (void)interstitialDidClose:(id)interstitialAd {
    NSLog(@"关闭");
    [self logInfo:@"关闭"];
}

- (void)interstitialCloseTarget:(id)interstitialAd {
    NSLog(@"关闭落地页");
    [self logInfo:@"关闭落地页"];
}

@end
