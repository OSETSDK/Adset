//
//  OSETDemoSlotPresets.m
//  OSETSDKDemo
//
//  Demo 内置「媒体账户」表：一个 AppID + 各广告类型下的一批广告位。
//

#import "OSETDemoSlotPresets.h"

OSETDemoAdType const OSETDemoAdTypeRewardVideo = @"rewardVideo";
OSETDemoAdType const OSETDemoAdTypeInterstitial = @"interstitial";
OSETDemoAdType const OSETDemoAdTypeBanner = @"banner";
OSETDemoAdType const OSETDemoAdTypeSplash = @"splash";
OSETDemoAdType const OSETDemoAdTypeNative = @"native";
OSETDemoAdType const OSETDemoAdTypeNativeData = @"nativeData";

@interface OSETDemoSlotPreset ()

@property (nonatomic, copy) NSString *name;
@property (nonatomic, copy) NSString *slotId;

+ (instancetype)presetWithName:(NSString *)name slotId:(NSString *)slotId;

@end

@implementation OSETDemoSlotPreset

+ (instancetype)presetWithName:(NSString *)name slotId:(NSString *)slotId {
    OSETDemoSlotPreset *preset = [[self alloc] init];
    preset.name = name;
    preset.slotId = slotId;
    return preset;
}

@end

@interface OSETDemoMediaAccount ()

@property (nonatomic, copy) NSString *name;
@property (nonatomic, copy) NSString *appId;
@property (nonatomic, copy) NSDictionary<OSETDemoAdType, NSArray<OSETDemoSlotPreset *> *> *slots;

@end

@implementation OSETDemoMediaAccount

- (NSArray<OSETDemoSlotPreset *> *)presetsForAdType:(OSETDemoAdType)adType {
    if (adType.length == 0) {
        return @[];
    }
    return self.slots[adType] ?: @[];
}

- (NSString *)defaultSlotIdForAdType:(OSETDemoAdType)adType {
    for (OSETDemoSlotPreset *preset in [self presetsForAdType:adType]) {
        if (preset.slotId.length > 0) {
            return preset.slotId;
        }
    }
    return nil;
}

@end

@implementation OSETDemoSlotPresets

+ (NSArray<OSETDemoMediaAccount *> *)allAccounts {
    return @[];
}

+ (OSETDemoMediaAccount *)accountMatchingAppId:(NSString *)appId {
    NSString *trimmed = [appId stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (trimmed.length == 0) {
        return nil;
    }
    for (OSETDemoMediaAccount *account in [self allAccounts]) {
        if ([account.appId isEqualToString:trimmed]) {
            return account;
        }
    }
    return nil;
}

@end
