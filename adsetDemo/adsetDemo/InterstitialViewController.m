#import "AdExampleViewController.h"
#import <OSETSDK/OSETSDK.h>

@interface InterstitialViewController () <OSETInterstitialAdDelegate>
@property (nonatomic, strong) OSETInterstitialAd *ad;
@end

@implementation InterstitialViewController

+ (NSString *)formatName { return @"插屏"; }

- (void)loadAdWithSlotID:(NSString *)slotID {
    self.ad = [[OSETInterstitialAd alloc] initWithSlotId:slotID];
    self.ad.delegate = self;
    [self.ad loadInterstitialAdData];
}

- (void)interstitialDidReceiveSuccess:(id)ad slotId:(NSString *)slotID {
    if (ad != self.ad) return;
    if (!self.view.window || !self.ad.isAdValid) {
        self.ad = nil;
        [self finishWithMessage:@"插屏当前不可展示，请重新加载"];
        return;
    }
    self.statusLabel.text = @"插屏已加载";
    [self.ad showInterstitialFromRootViewController:self];
}

- (void)interstitialLoadToFailed:(id)ad error:(NSError *)error {
    if (ad != self.ad) return;
    self.ad = nil;
    [self finishWithMessage:error.localizedDescription];
}

- (void)interstitialDidClose:(id)ad {
    if (ad != self.ad) return;
    self.ad = nil;
    [self finishWithMessage:@"插屏已关闭"];
}

@end
