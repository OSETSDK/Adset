//
//  SplashViewController.m
//  YhsADSProject
//
//  Created by 熊俊 on 2019/11/8.
//  Copyright © 2019 熊俊. All rights reserved.
//

#import "SplashViewController.h"
#import <Adset/OSETSDK.h>
#import "OSETSplashBottomView.h"

@interface SplashViewController ()<OSETSplashAdDelegate>

@end

@implementation SplashViewController

// MARK: - life cycle

- (void)viewDidLoad {
    [super viewDidLoad];
    self.requestActionTitle = @"请求并展示";
}

// MARK: - override

- (OSETBaseAd *)makeAdInstance {
    // 新请求替换旧对象后，忽略旧请求的异步回调。
    self.splashAd.delegate = nil;
    NSLog(@"oset-创建开屏广告对象");
    UIWindow *window = self.view.window;
    OSETSplashAd *ad = [[OSETSplashAd alloc] initWithSlotId:self.slotId
                                                       window:window
                                                   bottomView:[self makeBottomView]];
    self.splashAd = ad;
    ad.delegate = self;
    return ad;
}

- (void)normalLoadAd:(OSETBaseAd *)ad {
    [(OSETSplashAd *)ad loadSplashAd];
}

// MARK: - private
- (UIColor *)randomColor {
    CGFloat red = arc4random_uniform(256) / 255.0;
    CGFloat green = arc4random_uniform(256) / 255.0;
    CGFloat blue = arc4random_uniform(256) / 255.0;
    return [UIColor colorWithRed:red green:green blue:blue alpha:1.0];
}
- (OSETSplashBottomView *)makeBottomView {
    OSETSplashBottomView *bottomView = [OSETSplashBottomView new];
    bottomView.frame = CGRectMake(0, 0, [UIScreen mainScreen].bounds.size.width, 100);
    bottomView.image = [UIImage imageNamed:@"AppIcon"];
    bottomView.contentMode = UIViewContentModeCenter;
    bottomView.backgroundColor = [self randomColor];
    return bottomView;
}

// MARK: - delegate
// MARK: OSETSplashAdDelegate

- (void)splashDidReceiveSuccess:(id)splashAd slotId:(NSString *)slotId {
    if (splashAd != self.splashAd) return;
    NSLog(@"splashDidReceiveSuccess加载成功 %@,", splashAd);
    [self logSuccess:@"请求成功 slotId=%@ eCPM=%ld", slotId, (long)self.splashAd.eCPM];
    self.splashAd.bottomView = [self makeBottomView];
    [self.splashAd showSplashAd];
}

- (void)splashLoadToFailed:(id)splashAd error:(NSError *)error {
    if (splashAd != self.splashAd) return;
    NSLog(@"splashLoadToFailed加载失败%@", error);
    [self logFailure:@"请求失败 %@", error.localizedDescription];
}

- (void)splashAdExposured:(id)splashAd {
    NSLog(@"splashAdExposured曝光");
    [self logEvent:@"曝光"];
}

- (void)splashAdExposuredToFailed:(id)splashAd error:(NSError *)error {
    NSLog(@"splashAdExposuredToFailed曝光失败%@", error);
    [self logFailure:@"曝光失败 %@", error.localizedDescription];
}

// 点击和关闭参数可能是渠道对象，旧请求在替换时已解除 delegate。
- (void)splashDidClick:(id)splashAd {
    NSLog(@"splashDidClick点击");
    [self logEvent:@"点击"];
}

- (void)splashWillClose:(id)splashAd {
    NSLog(@"splashWillClose将要关闭");
    [self logInfo:@"将要关闭"];
}

- (void)splashDidClose:(id)splashAd {
    NSLog(@"bottomView 关闭 splashDidClose");
    [self logInfo:@"关闭"];
}

- (void)splashCloseTarget:(id)splashAd {
    NSLog(@"oset开屏关闭了落地页");
    [self logInfo:@"关闭落地页"];
}

@end
