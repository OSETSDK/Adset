#import <Foundation/Foundation.h>

/** 聚合、渠道与请求上报共用的广告类型，与服务端及安卓枚举一致；信息流渲染方式单独传递。 */
typedef NS_ENUM(NSInteger, OSETAdType) {
    OSETAdTypeUnknown = -1,
    OSETAdTypeSplash = 0,
    OSETAdTypeBanner = 1,
    OSETAdTypeInteraction = 2,
    OSETAdTypeReward = 4,
    OSETAdTypeFeed = 5,
};

/** 仅接受协议定义的五种广告类型，未知值及保留值3均无效。 */
NS_INLINE BOOL OSETAdTypeIsValid(OSETAdType adType) {
    switch (adType) {
        case OSETAdTypeSplash:
        case OSETAdTypeBanner:
        case OSETAdTypeInteraction:
        case OSETAdTypeReward:
        case OSETAdTypeFeed: return YES;
        default: return NO;
    }
}
