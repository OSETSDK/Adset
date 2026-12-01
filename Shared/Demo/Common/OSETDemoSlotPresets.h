//
//  OSETDemoSlotPresets.h
//  OSETSDKDemo
//
//  Demo 内置「媒体账户」表：一个 AppID + 各广告类型下的一批广告位。
//  广告位与 AppID 是配套的，换账户即整套切换（AppID 重启生效，广告位回到该账户默认位）。
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NSString *OSETDemoAdType NS_STRING_ENUM;

FOUNDATION_EXPORT OSETDemoAdType const OSETDemoAdTypeRewardVideo;
FOUNDATION_EXPORT OSETDemoAdType const OSETDemoAdTypeInterstitial;
FOUNDATION_EXPORT OSETDemoAdType const OSETDemoAdTypeBanner;
FOUNDATION_EXPORT OSETDemoAdType const OSETDemoAdTypeSplash;
FOUNDATION_EXPORT OSETDemoAdType const OSETDemoAdTypeNative;
FOUNDATION_EXPORT OSETDemoAdType const OSETDemoAdTypeNativeData;

/// 单个广告位预设（别名 + ID）。同一个 AppID 下同类型可能有多个位。
@interface OSETDemoSlotPreset : NSObject

@property (nonatomic, copy, readonly) NSString *name;
@property (nonatomic, copy, readonly) NSString *slotId;

@end

/// 媒体账户 = 一个 AppID + 各广告类型下的一批广告位。
@interface OSETDemoMediaAccount : NSObject

@property (nonatomic, copy, readonly) NSString *name;
@property (nonatomic, copy, readonly) NSString *appId;

/// 该账户在某广告类型下的全部广告位（可能为空数组）。
- (NSArray<OSETDemoSlotPreset *> *)presetsForAdType:(OSETDemoAdType)adType;

/// 该账户某类型的默认位（第一个非空位），没有则返回 nil。
- (nullable NSString *)defaultSlotIdForAdType:(OSETDemoAdType)adType;

@end

@interface OSETDemoSlotPresets : NSObject

+ (NSArray<OSETDemoMediaAccount *> *)allAccounts;

+ (nullable OSETDemoMediaAccount *)accountMatchingAppId:(nullable NSString *)appId;

@end

NS_ASSUME_NONNULL_END
