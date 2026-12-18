//
//  OSETCustomerToNativeAdapter.m
//
//

#import "OSETCustomerToNativeAdapter.h"
#include <string.h>
#import "OSETNativeCustomEvent.h"
#import "OSETNativeCustomRenderer.h"

@interface OSETCustomerToNativeAdapter ()<OSETNativeAdDelegate>
@property (nonatomic, assign) NSUInteger loadGeneration;

@property (nonatomic, strong) OSETNativeCustomEvent *customEvent;
@property (nonatomic, strong) OSETNativeAd *nativeAd;
@property (nonatomic, strong) OSETNativeDataAd *nativeDataAd;

@end

@implementation OSETCustomerToNativeAdapter

#pragma mark - init
- (void)loadADWithArgument:(ATAdMediationArgument *)argument {
    if (!NSThread.isMainThread) {
        dispatch_async(dispatch_get_main_queue(), ^{ [self loadADWithArgument:argument]; });
        return;
    }
    self.nativeAd.delegate = nil;
    self.nativeDataAd.delegate = nil;
    self.nativeAd = nil;
    self.nativeDataAd = nil;
    _customEvent.adStatusBridge = nil;
    self.customEvent = nil;
    NSUInteger generation = ++self.loadGeneration;

    dispatch_async(dispatch_get_main_queue(), ^{
        if (generation != self.loadGeneration) return;
        id localInfo = argument.localInfoDic;
        id sizeValue = [localInfo isKindOfClass:NSDictionary.class] ? localInfo[kATExtraInfoNativeAdSizeKey] : nil;
        CGSize size = CGSizeZero;
        if ([sizeValue isKindOfClass:NSValue.class] && strcmp([sizeValue objCType], @encode(CGSize)) == 0) {
            size = [sizeValue CGSizeValue];
        }
        UIViewController *rootVC = argument.viewController ?: [ATGeneralManage getCurrentViewControllerWithWindow:nil];
        id serverContent = argument.serverContentDic;
        id express = [serverContent isKindOfClass:NSDictionary.class] ? serverContent[@"isExpressAd"] : nil;
        NSString *slotId = [self osetSlotIdFromServerContent:serverContent];
        if (!slotId.length) {
            NSError *error = [NSError errorWithDomain:@"OSETAnyThinkAdapter" code:200008
                                             userInfo:@{NSLocalizedDescriptionKey: @"自渲染广告位缺失"}];
            [self.customEvent.adStatusBridge atOnAdLoadFailed:error adExtra:nil];
            return;
        }
        if ([express respondsToSelector:@selector(boolValue)] && [express boolValue]) {
            self.nativeAd = [[OSETNativeAd alloc] initWithSlotId:slotId size:size rootViewController:rootVC];
            self.nativeAd.delegate = self.customEvent;
            [self.nativeAd loadAdData];
        } else {
            self.nativeDataAd = [[OSETNativeDataAd alloc] initWithSlotId:slotId size:size rootViewController:rootVC];
            self.nativeDataAd.delegate = self.customEvent;
            [self.nativeDataAd loadAdData];
        }
    });
}

#pragma mark - C2S Win Loss
- (void)didReceiveBidResult:(ATBidWinLossResult *)result {
    [OSETCustomBaseAdapter reportBidResult:result forAd:_customEvent.biddingAd];
}

#pragma mark - lazy
- (OSETNativeCustomEvent *)customEvent{
    if (_customEvent == nil) {
        _customEvent = [[OSETNativeCustomEvent alloc] init];
        _customEvent.adStatusBridge = self.adStatusBridge;
    }
    return _customEvent;
}

@end
