#import "AdExampleViewController.h"
#import <OSETSDK/OSETSDK.h>

@interface BannerViewController () <OSETBannerAdDelegate>
@property (nonatomic, strong) OSETBannerAd *ad;
@property (nonatomic, strong) UIView *bannerView;
@end

@implementation BannerViewController

+ (NSString *)formatName { return @"Banner"; }

- (void)loadAdWithSlotID:(NSString *)slotID {
    self.ad.delegate = nil;
    [self removeAdView];
    self.bannerView = nil;
    CGRect rect = CGRectMake(0, 0, self.adContainer.bounds.size.width, 70);
    self.ad = [[OSETBannerAd alloc] initWithSlotId:slotID rootViewController:self rect:rect];
    self.ad.delegate = self;
    [self.ad loadAdData];
}

- (void)bannerDidReceiveSuccess:(id)bannerView slotId:(NSString *)slotID {
    if (![bannerView isKindOfClass:UIView.class]) {
        self.ad = nil;
        [self finishWithMessage:@"未获取到 Banner 视图"];
        return;
    }
    self.bannerView = bannerView;
    [self displayView:self.bannerView];
    [self finishWithMessage:@"Banner 已加载"];
}

- (void)bannerDidExposures:(id)bannerView {
    if (bannerView == self.bannerView) self.statusLabel.text = @"Banner 已展示";
}

- (void)bannerLoadToFailed:(id)ad error:(NSError *)error {
    if (ad != self.ad) return;
    self.ad = nil;
    [self finishWithMessage:error.localizedDescription];
}

- (void)bannerDidClose:(id)bannerView {
    if (bannerView != self.bannerView) return;
    [self removeAdView];
    self.bannerView = nil;
    self.ad = nil;
    [self finishWithMessage:@"Banner 已关闭"];
}

@end
