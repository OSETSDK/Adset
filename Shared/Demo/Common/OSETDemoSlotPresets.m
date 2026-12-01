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

@interface OSETDemoSlotPresets ()

+ (OSETDemoMediaAccount *)accountWithName:(NSString *)name
                                    appId:(NSString *)appId
                                    slots:(NSDictionary<OSETDemoAdType, NSArray<OSETDemoSlotPreset *> *> *)slots;

@end

@implementation OSETDemoSlotPresets

+ (NSArray<OSETDemoMediaAccount *> *)allAccounts {
    static NSArray<OSETDemoMediaAccount *> *accounts = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        accounts = @[
            [self accountWithName:@"新势力" appId:@"087802086A9899D7" slots:@{
                OSETDemoAdTypeSplash: @[
                    [OSETDemoSlotPreset presetWithName:@"开屏" slotId:@"FBCB307A893F6EDED55BCC5A98048245"],
                ],
                OSETDemoAdTypeRewardVideo: @[
                    [OSETDemoSlotPreset presetWithName:@"激励视频" slotId:@"26CCA210DEFA09A153C2ADDBE8076A88"],
                ],
                OSETDemoAdTypeInterstitial: @[
                    [OSETDemoSlotPreset presetWithName:@"插屏" slotId:@"DF2E7AB6CB02D4A90662C0D02E5DD909"],
                ],
                OSETDemoAdTypeBanner: @[
                    [OSETDemoSlotPreset presetWithName:@"banner" slotId:@"29B9986FDA5C424ED98AD7802D0396DA"],
                ],
                OSETDemoAdTypeNative: @[
                    [OSETDemoSlotPreset presetWithName:@"信息流-模板" slotId:@"BC7285B1D9445D9B2CBEF8689764DEE3"],
                ],
                OSETDemoAdTypeNativeData: @[
                    [OSETDemoSlotPreset presetWithName:@"信息流-自渲染" slotId:@"E5B496CCF645EF96B0749EB100C36419"],
                ],
            }],
        ];
    });
    return accounts;
}

+ (OSETDemoMediaAccount *)accountWithName:(NSString *)name
                                    appId:(NSString *)appId
                                    slots:(NSDictionary<OSETDemoAdType, NSArray<OSETDemoSlotPreset *> *> *)slots {
    OSETDemoMediaAccount *account = [OSETDemoMediaAccount new];
    account.name = name;
    account.appId = appId;
    account.slots = slots;
    return account;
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
