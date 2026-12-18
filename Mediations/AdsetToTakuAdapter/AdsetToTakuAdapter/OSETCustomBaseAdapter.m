//
//  OSETCustomBaseAdapter.m
//
//

#import "OSETCustomBaseAdapter.h"
#import <math.h>

/** 竞价价格沿用人民币分；非法、负值或超出可表示范围的价格不回传。 */
static NSNumber *OSETBidPrice(id value) {
    if (![value isKindOfClass:NSString.class]) return nil;
    NSScanner *scanner = [NSScanner scannerWithString:value];
    double price = 0;
    if (![scanner scanDouble:&price] || !scanner.isAtEnd || !isfinite(price) || price < 0 || price >= (double)NSIntegerMax) return nil;
    return @(price);
}

@implementation OSETCustomBaseAdapter

#pragma mark - adapter init class name define
- (Class)initializeClassName {
    return [OSETCustomInitAdapter class];
}

- (nullable NSString *)osetSlotIdFromServerContent:(NSDictionary *)serverContent {
    if (![serverContent isKindOfClass:NSDictionary.class]) return nil;
    for (NSString *key in @[@"slot_id", @"unit_id"]) {
        id value = serverContent[key];
        if ([value isKindOfClass:NSString.class] && [value length] > 0) {
            return value;
        }
    }
    return nil;
}

#pragma mark - tools
+ (NSMutableDictionary *)getC2SInfo:(NSInteger)ecpm {

    NSMutableDictionary *infoDic = [NSMutableDictionary dictionary];

    NSString *priceStr = [NSString stringWithFormat:@"%ld",ecpm];

    if ([priceStr doubleValue] < 0) {
        priceStr = @"0";
    }

    [infoDic AT_setDictValue:priceStr key:ATAdSendC2SBidPriceKey];
    [infoDic AT_setDictValue:@(ATBiddingCurrencyTypeCNYCents) key:ATAdSendC2SCurrencyTypeKey];

    return infoDic;
}

+ (NSMutableDictionary *)getLossInfoResult:(ATBidWinLossResult *)result {
    NSMutableDictionary *info = [NSMutableDictionary dictionary];
    OSETBiddingFailureReason reason = OSETBiddingFailureReasonOther;
    switch (result.lossReasonType) {
        case ATBiddingLossWithLowPriceInNormal: reason = OSETBiddingFailureReasonBelowFloorPrice; break;
        case ATBiddingLossWithLowPriceInHB: reason = OSETBiddingFailureReasonLowBid; break;
        case ATBiddingLossWithBiddingTimeOut: reason = OSETBiddingFailureReasonTimeout; break;
        case ATBiddingLossWithExpire: reason = OSETBiddingFailureReasonExpired; break;
        case ATBiddingLossWithFloorFilter: reason = OSETBiddingFailureReasonBelowFloorPrice; break;
        default: break;
    }
    info[OSETBiddingInfoLossReasonKey] = @(reason);
    info[@"rawLossReason"] = @(result.lossReasonType);
    NSNumber *price = OSETBidPrice(result.winPrice);
    if (price) {
        info[OSETBiddingInfoWinPriceKey] = price;
        if (price.doubleValue > 0) info[OSETBiddingInfoBiddingPriceKey] = price;
    }
    return info;
}

+ (NSMutableDictionary *)getWinInfoResult:(ATBidWinLossResult *)result {
    NSMutableDictionary *info = [NSMutableDictionary dictionary];
    NSNumber *price = OSETBidPrice(result.winPrice);
    // 部分 Taku 版本仅在扩展字典中提供竞胜价，避免漏传后回退到 SDK 原价。
    if (!price && [result.userInfoDic isKindOfClass:NSDictionary.class]) {
        price = OSETBidPrice(result.userInfoDic[kATWinLossAdTypekeyWinPrice]);
    }
    if (price && price.doubleValue > 0) info[OSETBiddingInfoBiddingPriceKey] = price;
    // 平台回调沿用出价时声明的人民币分；未知二价按0传入SDK。
    info[@"secondPrice"] = OSETBidPrice(result.secondPrice) ?: @0;
    return info;
}

+ (void)reportBidResult:(ATBidWinLossResult *)result forAd:(id)ad {
    if (![result isKindOfClass:ATBidWinLossResult.class] ||
        (![ad isKindOfClass:OSETBaseAd.class] && ![ad isKindOfClass:OSETBaseView.class])) return;
    if (result.bidResultType != ATBidWinLossResultTypeWin && result.bidResultType != ATBidWinLossResultTypeLoss) return;
    BOOL win = result.bidResultType == ATBidWinLossResultTypeWin;
    NSMutableDictionary *info = win ? [self getWinInfoResult:result] : [self getLossInfoResult:result];
    info[OSETBiddingInfoExtraKey] = @{@"mediation": @"Taku", @"win": @(win)};
    NSDictionary *snapshot = info.copy;
    dispatch_block_t report = ^{
        if (win && [ad respondsToSelector:@selector(reportBiddingWinWithInfo:)]) [ad reportBiddingWinWithInfo:snapshot];
        else if (!win && [ad respondsToSelector:@selector(reportBiddingLossWithInfo:)]) [ad reportBiddingLossWithInfo:snapshot];
    };
    if (NSThread.isMainThread) report();
    else dispatch_async(dispatch_get_main_queue(), report);
}

@end
