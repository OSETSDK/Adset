#import "AdExampleViewController.h"
#import <OSETSDK/OSETSDK.h>

@interface SplashViewController () <OSETSplashAdDelegate>
@property (nonatomic, strong) OSETSplashAd *ad;
@end

@implementation SplashViewController

+ (NSString *)formatName { return @"开屏"; }

- (void)loadAdWithSlotID:(NSString *)slotID {
    UIWindow *window = self.view.window;
    if (!window) {
        [self finishWithMessage:@"当前窗口不可用"];
        return;
    }

    // 为本次开屏单独创建底部品牌区。
    UILabel *brand = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, window.bounds.size.width, 90)];
    brand.backgroundColor = UIColor.systemBackgroundColor;
    brand.textAlignment = NSTextAlignmentCenter;
    brand.font = [UIFont boldSystemFontOfSize:22];
    brand.text = @"Adset";
    self.ad = [[OSETSplashAd alloc] initWithSlotId:slotID window:window bottomView:brand];
    self.ad.delegate = self;
    [self.ad loadSplashAd];
}

- (void)splashDidReceiveSuccess:(id)ad slotId:(NSString *)slotID {
    if (ad != self.ad) return;
    if (!self.view.window || !self.ad.isAdValid) {
        self.ad = nil;
        [self finishWithMessage:@"开屏当前不可展示，请重新加载"];
        return;
    }
    self.statusLabel.text = @"开屏已加载";
    [self.ad showSplashAd];
}

- (void)splashLoadToFailed:(id)ad error:(NSError *)error {
    if (ad != self.ad) return;
    self.ad = nil;
    [self finishWithMessage:error.localizedDescription];
}

- (void)splashAdExposuredToFailed:(id)ad error:(NSError *)error {
    [self splashLoadToFailed:ad error:error];
}

- (void)splashDidClose:(id)ad {
    if (ad != self.ad) return;
    self.ad = nil;
    [self finishWithMessage:@"开屏已关闭"];
}

@end
