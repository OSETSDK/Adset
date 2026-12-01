//
//  OSETDemoConfig.m
//  OSETSDKDemo
//
//  Demo 本地配置（NSUserDefaults）
//

#import "OSETDemoConfig.h"
#import <Adset/OSETSDK.h>

static NSString *const kOSETDemoAppIdKey = @"oset.demo.appId";
static NSString *const kOSETDemoSlotIdKeyPrefix = @"oset.demo.slotId.";
static NSString *const kOSETDemoPresetVersionKey = @"oset.demo.presetVersion";
static NSString *const kOSETDemoPrivacyKeyPrefix = @"oset.demo.privacy.";
static NSString *const kOSETDemoPrivacyShakeKey = @"oset.demo.privacy.disableShake";
static NSString *const kOSETDemoPrivacyPersonalAdsKey = @"oset.demo.privacy.personalAds";
static NSString *const kOSETDemoPrivacyLocationKey = @"oset.demo.privacy.location";

@interface OSETDemoConfig ()

@property (nonatomic, copy, nullable) NSString *launchAppId;

@end

@implementation OSETDemoConfig

// MARK: - init

- (instancetype)init {
    self = [super init];
    if (self) {
        OSETDemoMediaAccount *account = [OSETDemoSlotPresets allAccounts].firstObject;
        NSString *version = [NSString stringWithFormat:@"20261123|%@|%@", account.appId,
                             [account defaultSlotIdForAdType:OSETDemoAdTypeSplash]];
        NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
        // 账户预设变化时更新默认广告位，保留隐私设置。
        if (![[defaults stringForKey:kOSETDemoPresetVersionKey] isEqualToString:version]) {
            [self selectAccount:account];
            [defaults setObject:version forKey:kOSETDemoPresetVersionKey];
        }
    }
    return self;
}

+ (instancetype)sharedConfig {
    static OSETDemoConfig *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[self alloc] init];
    });
    return instance;
}

+ (BOOL)isCoreOnlyPackage {
#if OSET_DEMO_CORE_ONLY
    return YES;
#else
    return NO;
#endif
}

+ (NSString *)demoDisplayName {
    return [self isCoreOnlyPackage] ? @"OSETSDKCore" : @"OSETSDK";
}

+ (NSString *)sdkPackageName {
    return [self isCoreOnlyPackage] ? @"OSETSDKCore" : @"OSETSDK";
}

// MARK: - public

/** 返回已保存的媒体 ID。未配置时使用预设账户。 */
- (NSString *)appId {
    NSString *saved = [self trim:[[NSUserDefaults standardUserDefaults] stringForKey:kOSETDemoAppIdKey]];
    return saved.length > 0 ? saved : [self trim:[OSETDemoSlotPresets allAccounts].firstObject.appId];
}

- (void)setAppId:(NSString *)appId {
    NSString *previousAppId = self.appId;
    NSString *trimmed = [self trim:appId];
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    if (trimmed.length == 0) {
        [defaults removeObjectForKey:kOSETDemoAppIdKey];
    } else {
        [defaults setObject:trimmed forKey:kOSETDemoAppIdKey];
    }
    if (![previousAppId isEqualToString:self.appId]) {
        [self resetAllSlotIds];
    }
    [defaults synchronize];
}

- (void)freezeLaunchAppId {
    self.launchAppId = self.appId;
}

/** 读取禁摇设置，未保存时与SDK默认值一致。 */
- (BOOL)disableShake {
    return [[NSUserDefaults standardUserDefaults] boolForKey:kOSETDemoPrivacyShakeKey];
}

- (void)setDisableShake:(BOOL)disableShake {
    [[NSUserDefaults standardUserDefaults] setBool:disableShake forKey:kOSETDemoPrivacyShakeKey];
}

/** 未保存过的个性化设置默认开启，显式关闭值继续保留。 */
- (BOOL)isEnablePersonalAds {
    return [NSUserDefaults.standardUserDefaults objectForKey:kOSETDemoPrivacyPersonalAdsKey] == nil
        || [NSUserDefaults.standardUserDefaults boolForKey:kOSETDemoPrivacyPersonalAdsKey];
}

- (void)setIsEnablePersonalAds:(BOOL)isEnablePersonalAds {
    [NSUserDefaults.standardUserDefaults setBool:isEnablePersonalAds forKey:kOSETDemoPrivacyPersonalAdsKey];
}

/** 未保存过的定位设置默认开启，系统授权由独立入口管理。 */
- (BOOL)isEnableLocation {
    return [NSUserDefaults.standardUserDefaults objectForKey:kOSETDemoPrivacyLocationKey] == nil
        || [NSUserDefaults.standardUserDefaults boolForKey:kOSETDemoPrivacyLocationKey];
}

- (void)setIsEnableLocation:(BOOL)isEnableLocation {
    [NSUserDefaults.standardUserDefaults setBool:isEnableLocation forKey:kOSETDemoPrivacyLocationKey];
}

- (void)applyPrivacySwitchesToSDK {
    OSETSettings *settings = OSETSettings.shared;
    settings.disableShake = self.disableShake;
    settings.personalAdsEnabled = self.isEnablePersonalAds;
    settings.locationCollectionEnabled = self.isEnableLocation;
}

- (BOOL)needsRelaunchToApplyAppId {
    if (self.launchAppId.length == 0) {
        return NO;
    }
    return ![self.launchAppId isEqualToString:self.appId];
}

- (OSETDemoMediaAccount *)runningAccount {
    NSString *appId = self.launchAppId.length > 0 ? self.launchAppId : self.appId;
    return [OSETDemoSlotPresets accountMatchingAppId:appId];
}

- (OSETDemoMediaAccount *)pendingAccount {
    return [OSETDemoSlotPresets accountMatchingAppId:self.appId];
}

- (void)selectAccount:(OSETDemoMediaAccount *)account {
    if (!account) {
        return;
    }
    self.appId = account.appId; // 写 defaults，重启后生效（等于默认值则移除 key）
    [self resetAllSlotIds];     // 清掉旧账户的位，让各类型回到新账户默认位
}

- (NSString *)slotIdForAdType:(OSETDemoAdType)adType {
    NSString *key = [self slotIdKeyForAdType:adType];
    if (key) {
        NSString *saved = [self trim:[[NSUserDefaults standardUserDefaults] stringForKey:key]];
        if (saved.length > 0) {
            return saved;
        }
    }
    NSString *fallback = [self.runningAccount defaultSlotIdForAdType:adType];
    return fallback ?: @"";
}

- (void)setSlotId:(NSString *)slotId forAdType:(OSETDemoAdType)adType {
    NSString *key = [self slotIdKeyForAdType:adType];
    if (!key) {
        return;
    }
    NSString *trimmed = [self trim:slotId];
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    if (trimmed.length == 0) {
        [defaults removeObjectForKey:key];
    } else {
        [defaults setObject:trimmed forKey:key];
    }
    [defaults synchronize];
}

- (void)resetAll {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSArray<NSString *> *keys = defaults.dictionaryRepresentation.allKeys;
    for (NSString *key in keys) {
        if ([key isEqualToString:kOSETDemoAppIdKey] || [key hasPrefix:kOSETDemoSlotIdKeyPrefix]
            || [key hasPrefix:kOSETDemoPrivacyKeyPrefix]) {
            [defaults removeObjectForKey:key];
        }
    }
    [defaults synchronize];
    [self applyPrivacySwitchesToSDK];
}

// MARK: - private

- (void)resetAllSlotIds {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSArray<NSString *> *keys = defaults.dictionaryRepresentation.allKeys;
    for (NSString *key in keys) {
        if ([key hasPrefix:kOSETDemoSlotIdKeyPrefix]) {
            [defaults removeObjectForKey:key];
        }
    }
    [defaults synchronize];
}

- (nullable NSString *)slotIdKeyForAdType:(OSETDemoAdType)adType {
    if (adType.length == 0) {
        return nil;
    }
    return [kOSETDemoSlotIdKeyPrefix stringByAppendingString:adType];
}

- (NSString *)trim:(nullable NSString *)text {
    if (![text isKindOfClass:[NSString class]]) {
        return @"";
    }
    return [text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
}

@end
