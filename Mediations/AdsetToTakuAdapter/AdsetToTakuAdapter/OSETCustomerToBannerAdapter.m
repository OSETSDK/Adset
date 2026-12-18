//
//  OSETCustomerToBannerAdapter.m
//
//

#import "OSETCustomerToBannerAdapter.h"
#import "OSETBannerCustomEvent.h"

@interface OSETCustomerToBannerAdapter()
@property (nonatomic, assign) NSUInteger loadGeneration;

@property (nonatomic, strong) OSETBannerCustomEvent * bannerDelegate;

@property (nonatomic, strong) OSETBannerAd * bannerAd;

@end

@implementation OSETCustomerToBannerAdapter

#pragma mark - Ad load
- (void)loadADWithArgument:(ATAdMediationArgument *)argument {
    self.bannerAd.delegate = nil;
    self.bannerDelegate.adStatusBridge = nil;
    self.bannerDelegate = nil;
    NSUInteger generation = ++self.loadGeneration;

    dispatch_async(dispatch_get_main_queue(), ^{
        if (generation != self.loadGeneration) return;
        CGSize bannerSize = CGSizeMake(320, 50);
        if (!CGSizeEqualToSize(argument.bannerSize, CGSizeZero)) {
            bannerSize = argument.bannerSize;
        }
        NSString *osetSlotId = [self osetSlotIdFromServerContent:argument.serverContentDic];
        self.bannerAd = [[OSETBannerAd alloc] initWithSlotId:osetSlotId rootViewController:argument.viewController rect:CGRectMake(0, 0, bannerSize.width, bannerSize.height)];
        self.bannerAd.delegate  = self.bannerDelegate;
        [self.bannerAd loadAdData];
    });
}

#pragma mark - lazy
- (OSETBannerCustomEvent *)bannerDelegate{
    if (_bannerDelegate == nil) {
        _bannerDelegate = [[OSETBannerCustomEvent alloc] init];
        _bannerDelegate.adStatusBridge = self.adStatusBridge;
    }
    return _bannerDelegate;
}

#pragma mark - C2S Win Loss
- (void)didReceiveBidResult:(ATBidWinLossResult *)result {
    [OSETCustomBaseAdapter reportBidResult:result forAd:self.bannerAd];
}

@end
