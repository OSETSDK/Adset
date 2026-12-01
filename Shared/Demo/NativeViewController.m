//
//  NativeViewController.m
//  YhsADSProject
//
//  Created by 熊俊 on 2019/11/26.
//  Copyright © 2019 熊俊. All rights reserved.
//

#import "NativeViewController.h"
#import <Adset/OSETSDK.h>

@interface NativeViewController ()<OSETNativeAdDelegate>

@property (nonatomic, strong) OSETNativeAd *nativeAd;

@end

@implementation NativeViewController

// MARK: - life cycle

- (void)viewDidLoad {
    [super viewDidLoad];
    self.adPlaceholderHeight = 420;
}

- (void)dealloc {
    self.nativeAd.delegate = nil;
    self.nativeAd = nil;
    NSLog(@"NativeViewController dealloc");
}

// MARK: - override

- (OSETBaseAd *)makeAdInstance {
    // 新请求替换旧对象后，忽略旧请求的异步回调。
    self.nativeAd.delegate = nil;
    OSETNativeAd *ad = [[OSETNativeAd alloc] initWithSlotId:self.slotId
                                                        size:CGSizeMake([UIScreen mainScreen].bounds.size.width, 480)
                                          rootViewController:self];
    self.nativeAd = ad;
    ad.delegate = self;
    return ad;
}

- (void)normalLoadAd:(OSETBaseAd *)ad {
    [(OSETNativeAd *)ad loadAdData];
}

// MARK: - delegate
// MARK: OSETNativeAdDelegate

- (void)nativeExpressAdLoadSuccessWithNative:(id)native nativeExpressViews:(NSArray *)nativeExpressViews {
    if (native != self.nativeAd) return;
    NSLog(@"nativeExpressAdLoadSuccess %@", nativeExpressViews.firstObject);
    OSETBaseView *nativeExpressView = nativeExpressViews.firstObject;
    if (!nativeExpressView) {
        [self logFailure:@"请求成功但未返回广告 View"];
        return;
    }
    [self logSuccess:@"请求成功 %lu 条 eCPM=%ld", (unsigned long)nativeExpressViews.count, (long)nativeExpressView.eCPM];
    self.nativeAd.viewController = self;
    self.adView = nativeExpressView;
}

- (void)nativeExpressAdFailedToLoad:(id)nativeExpressAd error:(NSError *)error {
    if (nativeExpressAd != self.nativeAd) return;
    NSLog(@"1=----------%@", error);
    [self logFailure:@"请求失败 %@", error.localizedDescription];
}

- (void)nativeExpressAdRenderSuccess:(id)nativeExpressView {
    [self logInfo:@"渲染成功"];
    [self reloadFeed];
}

- (void)nativeExpressAdFailedToRender:(id)nativeExpressView {
    NSLog(@"1=渲染失败");
    [self logFailure:@"渲染失败"];
}

- (void)nativeExpressAdDidExposured:(id)nativeExpressView {
    NSLog(@"1=nativeExpressAdDidExposured = %@", nativeExpressView);
    [self logEvent:@"曝光"];
}

- (void)nativeExpressAdDidClick:(id)nativeExpressView {
    NSLog(@"1=nativeExpressAdDidClick = %@", nativeExpressView);
    [self logEvent:@"点击"];
}

- (void)nativeExpressAdDidClose:(id)nativeExpressView {
    NSLog(@"1=关闭 %@", nativeExpressView);
    [self logInfo:@"关闭"];
    if (self.adView == nativeExpressView) {
        self.adView = nil;
    }
}

@end
