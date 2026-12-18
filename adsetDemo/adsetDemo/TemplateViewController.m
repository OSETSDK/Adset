#import "AdExampleViewController.h"
#import <OSETSDK/OSETSDK.h>

@interface TemplateViewController () <OSETNativeAdDelegate>
@property (nonatomic, strong) OSETNativeAd *ad;
@property (nonatomic, strong) UIView *templateView;
@end

@implementation TemplateViewController

+ (NSString *)formatName { return @"模板信息流"; }

- (void)loadAdWithSlotID:(NSString *)slotID {
    [self clearTemplate];

    // 高度由 SDK 按模板内容确定。
    CGSize size = CGSizeMake(self.adContainer.bounds.size.width, 0);
    self.ad = [[OSETNativeAd alloc] initWithSlotId:slotID size:size rootViewController:self];
    self.ad.delegate = self;
    [self.ad loadAdData];
}

- (void)nativeExpressAdLoadSuccessWithNative:(id)ad nativeExpressViews:(NSArray *)views {
    if (ad != self.ad) return;
    if (![views.firstObject isKindOfClass:UIView.class]) {
        self.ad = nil;
        [self finishWithMessage:@"未获取到模板视图"];
        return;
    }
    self.templateView = views.firstObject;
    [self displayView:self.templateView];
    [self finishWithMessage:@"模板已加载"];
}

- (void)nativeExpressAdRenderSuccess:(id)view {
    if (view == self.templateView) [self displayView:self.templateView];
}

- (void)nativeExpressAdDidExposured:(id)view {
    if (view == self.templateView) self.statusLabel.text = @"模板已展示";
}

- (void)nativeExpressAdFailedToLoad:(id)ad error:(NSError *)error {
    if (ad != self.ad) return;
    self.ad = nil;
    [self finishWithMessage:error.localizedDescription];
}

- (void)nativeExpressAdFailedToRender:(id)view {
    if (view != self.templateView) return;
    [self clearTemplate];
    [self finishWithMessage:@"模板渲染失败"];
}

- (void)nativeExpressAdDidClose:(id)view {
    if (view != self.templateView) return;
    [self clearTemplate];
    [self finishWithMessage:@"模板已关闭"];
}

- (void)clearTemplate {
    self.ad.delegate = nil;
    [self removeAdView];
    self.templateView = nil;
    self.ad = nil;
}

@end
