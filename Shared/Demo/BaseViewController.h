//
//  BaseViewController.h
//  YhsADSProject
//
//  Created by 熊俊 on 2019/11/8.
//  Copyright © 2019 熊俊. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <Adset/OSETSDK.h>
#import <Adset/OSETBaseAd.h>
#import "OSETDemoEventLogView.h"
#import "OSETDemoSlotPresets.h"

NS_ASSUME_NONNULL_BEGIN

@interface BaseViewController : UIViewController

@property (nonatomic, copy, nullable) OSETDemoAdType adType;

@property (nonatomic, copy, nullable) NSString *slotId;

@property (nonatomic, strong, readonly) UITextField *textField;

@property (nonatomic, strong, readonly) UIButton *showBtn;

@property (nonatomic, strong, readonly) UIButton *playBtn;

@property (nonatomic, strong, readonly) UIView *contentView;

@property (nonatomic, assign) BOOL supportsPlayAction;

@property (nonatomic, copy, nullable) NSString *requestActionTitle;

@property (nonatomic, copy, nullable) NSString *playActionTitle;

@property (nonatomic, strong, nullable) OSETBannerAd *bannerAd;

@property (nonatomic, strong, nullable) OSETSplashAd *splashAd;

@property (nonatomic, strong, nullable) OSETInterstitialAd *interstitialAd;

@property (nonatomic, strong, nullable) OSETRewardVideoAd *rewardVideoAd;

/// 点击「请求广告」触发普通加载。
- (void)showAd;

/// 子类重写：创建广告对象并设置 delegate。
- (nullable OSETBaseAd *)makeAdInstance;

/// 子类重写：对给定广告对象发起**普通加载**（不带 token 的那条路径）。
- (void)normalLoadAd:(OSETBaseAd *)ad;

/// 点击「展示广告」触发，子类重写展示已缓存的广告（需 supportsPlayAction = YES）
- (void)playAd;

/// 子类重写，返回追加到导航栏右侧的按钮（排在「预设」左边）
- (NSArray<UIBarButtonItem *> *)additionalRightBarButtonItems;

/** 子类可在请求广告同一行追加一个控件，默认返回nil。 */
- (nullable UIView *)additionalRequestActionView;

- (void)logInfo:(NSString *)format, ... NS_FORMAT_FUNCTION(1, 2);

- (void)logSuccess:(NSString *)format, ... NS_FORMAT_FUNCTION(1, 2);

- (void)logFailure:(NSString *)format, ... NS_FORMAT_FUNCTION(1, 2);

- (void)logEvent:(NSString *)format, ... NS_FORMAT_FUNCTION(1, 2);

@end

NS_ASSUME_NONNULL_END
