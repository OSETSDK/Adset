//
//  BannerViewController.m
//  YhsADSProject
//
//  Created by 熊俊 on 2019/11/8.
//  Copyright © 2019 熊俊. All rights reserved.
//

#import "BannerViewController.h"
#import "OSETDemoTheme.h"
#import <Adset/OSETSDK.h>

@interface BannerViewController ()<OSETBannerAdDelegate>
/** 是否省略本页后续 Banner 请求的宽高，默认传入屏幕宽度，Banner 高为 90 点。 */
@property (nonatomic, assign) BOOL omitsBannerSize;
/** 当前请求宽高的提示文字，由页面持有。 */
@property (nonatomic, strong) UILabel *bannerSizeHintLabel;
@end

@implementation BannerViewController

// MARK: - life cycle

- (void)viewDidLoad {
    [super viewDidLoad];
    self.adPlaceholderHeight = 92;
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self updateBannerSizeHint];
}

- (void)dealloc {
    NSLog(@"BannerViewController dealloc");
}

// MARK: - override

/** 在请求广告同一行显示宽高开关及当前设置。 */
- (UIView *)additionalRequestActionView {
    UILabel *hint = [[UILabel alloc] init];
    hint.font = [UIFont systemFontOfSize:18];
    hint.textColor = [OSETDemoTheme secondaryTextColor];
    hint.adjustsFontSizeToFitWidth = YES;
    hint.minimumScaleFactor = 0.75;
    hint.textAlignment = NSTextAlignmentRight;
    self.bannerSizeHintLabel = hint;

    UISwitch *sizeSwitch = [[UISwitch alloc] init];
    sizeSwitch.on = !self.omitsBannerSize;
    sizeSwitch.accessibilityIdentifier = @"demo.banner.requestSize";
    sizeSwitch.accessibilityLabel = @"设置 Banner 宽高";
    sizeSwitch.accessibilityHint = @"开启后，下一次请求使用屏幕宽度和 90 点高度。关闭后，下一次请求省略宽高。";
    [sizeSwitch addTarget:self action:@selector(onToggleBannerSize:) forControlEvents:UIControlEventValueChanged];
    [sizeSwitch setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];

    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[hint, sizeSwitch]];
    row.axis = UILayoutConstraintAxisHorizontal;
    row.alignment = UIStackViewAlignmentCenter;
    row.spacing = 6;
    [self updateBannerSizeHint];
    return row;
}

/** 当前请求尺寸，单位pt。CGSizeZero表示未设置宽高。 */
- (CGSize)bannerRequestSize {
    if (self.omitsBannerSize) return CGSizeZero;
    UIScreen *screen = self.viewIfLoaded.window.windowScene.screen ?: UIScreen.mainScreen;
    return CGSizeMake(CGRectGetWidth(screen.bounds), 90.0);
}

/** 尺寸开关只作用于下一次请求。 */
- (void)onToggleBannerSize:(UISwitch *)sender {
    self.omitsBannerSize = !sender.isOn;
    [self updateBannerSizeHint];
}

/** 按本次会传入的实际尺寸更新开关旁的提示。 */
- (void)updateBannerSizeHint {
    CGSize size = [self bannerRequestSize];
    NSString *title = self.omitsBannerSize
        ? @"不设宽高" : [NSString stringWithFormat:@"宽高（%gx%g）", (double)size.width, (double)size.height];
    if (![self.bannerSizeHintLabel.text isEqualToString:title]) {
        self.bannerSizeHintLabel.text = title;
    }
}

- (OSETBaseAd *)makeAdInstance {
    CGSize size = [self bannerRequestSize];
    OSETBannerAd *ad = [[OSETBannerAd alloc] initWithSlotId:self.slotId
                                         rootViewController:self
                                                       rect:CGRectMake(0, 0, size.width, size.height)];
    self.bannerAd = ad;
    ad.delegate = self;
    return ad;
}

- (void)normalLoadAd:(OSETBaseAd *)ad {
    [(OSETBannerAd *)ad loadAdData];
}

// MARK: - delegate
// MARK: OSETBannerAdDelegate

- (void)bannerDidReceiveSuccess:(id)bannerView slotId:(NSString *)slotId {
    NSLog(@"========加载成功%@", bannerView);
    if (![bannerView isKindOfClass:[UIView class]]) {
        [self logFailure:@"请求成功但未返回广告 View"];
        return;
    }
    OSETBaseView *banner = bannerView;
    [self logSuccess:@"请求成功 slotId=%@ eCPM=%ld", slotId, (long)banner.eCPM];
    self.adView = banner;
}

- (void)bannerLoadToFailed:(id)bannerView error:(NSError *)error {
    NSLog(@"========失败%@", error);
    [self logFailure:@"请求失败 %@", error.localizedDescription];
}

- (void)bannerDidExposures:(id)banner {
    NSLog(@"bannerDidExposures %@", banner);
    [self logEvent:@"曝光"];
}

- (void)bannerDidClick:(id)bannerView {
    NSLog(@"bannerDidClick");
    [self logEvent:@"点击"];
}

- (void)bannerDidClose:(id)bannerView {
    [self logInfo:@"关闭"];
    self.adView = nil;
}

@end
