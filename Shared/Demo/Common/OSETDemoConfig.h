//
//  OSETDemoConfig.h
//  OSETSDKDemo
//
//  Demo 本地配置（NSUserDefaults）
//

#import <Foundation/Foundation.h>
#import "OSETDemoSlotPresets.h"

NS_ASSUME_NONNULL_BEGIN

@interface OSETDemoConfig : NSObject

@property (nonatomic, copy) NSString *appId;

/** 持久化的禁摇设置，默认NO；同时控制摇一摇与扭一扭。 */
@property (nonatomic, assign) BOOL disableShake;
/** 持久化的个性化广告与IDFA采集设置，默认YES。 */
@property (nonatomic, assign) BOOL isEnablePersonalAds;
/** 持久化的主动定位采集设置，默认YES，不代表系统授权。 */
@property (nonatomic, assign) BOOL isEnableLocation;

/** 将保存的隐私设置应用到新SDK；启动时在configure之前调用，运行中修改后再次调用。 */
- (void)applyPrivacySwitchesToSDK;

@property (nonatomic, copy, readonly, nullable) NSString *launchAppId;

@property (nonatomic, assign, readonly) BOOL needsRelaunchToApplyAppId;

+ (instancetype)sharedConfig;

+ (BOOL)isCoreOnlyPackage;

+ (NSString *)demoDisplayName;

+ (NSString *)sdkPackageName;

- (void)freezeLaunchAppId;

/// 当前运行中的媒体账户（按 launchAppId 匹配），匹配不到（手动自定义 AppID）返回 nil。
- (nullable OSETDemoMediaAccount *)runningAccount;

/// 重启后将生效的媒体账户（按 appId 匹配），匹配不到返回 nil。
- (nullable OSETDemoMediaAccount *)pendingAccount;

/// 切换媒体账户：写 AppID（重启生效）+ 清空所有广告位，让各类型回到新账户的默认位。
- (void)selectAccount:(OSETDemoMediaAccount *)account;

- (nullable NSString *)slotIdForAdType:(nullable OSETDemoAdType)adType;

- (void)setSlotId:(nullable NSString *)slotId forAdType:(nullable OSETDemoAdType)adType;

- (void)resetAll;

@end

NS_ASSUME_NONNULL_END
