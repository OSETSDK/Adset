#import <Foundation/Foundation.h>
@class CLLocation;

NS_ASSUME_NONNULL_BEGIN

/** SDK公共日志最低级别；Release已裁剪的Debug/Info调用点不能通过运行时设置恢复。 */
typedef NS_ENUM(NSInteger, OSETSettingsLogLevel) {
    OSETSettingsLogLevelDebug = 0,
    OSETSettingsLogLevelInfo,
    OSETSettingsLogLevelError,
    OSETSettingsLogLevelFault,
};

/** SDK进程共享设置；直接修改shared属性即生效，渠道和提供者读取同一有效值。 */
@interface OSETSettings : NSObject

#pragma mark - 生命周期 Life Circle

/** 返回进程内唯一设置实例；默认值只在首次创建时赋值，属性访问支持任意线程。 */
+ (instancetype)shared;
/** 禁止直接初始化，使用 shared 获取进程共享实例。 */
- (instancetype)init NS_UNAVAILABLE;
/** 禁止直接创建，使用 shared 获取进程共享实例。 */
+ (instancetype)new NS_UNAVAILABLE;

#pragma mark - 公开属性

/// 个性化广告开关，默认YES。
@property (atomic, assign) BOOL personalAdsEnabled;
/// 程序化推荐开关，默认YES。
@property (atomic, assign) BOOL programRecommendState;
/// 主动采集定位开关，默认YES；仅使用已有定位授权。
@property (atomic, assign) BOOL locationCollectionEnabled;
/// 接入方提供的位置；禁止主动采集时使用，nil清空后使用零坐标。
@property (atomic, copy, nullable) CLLocation *location;
/// 全局禁摇开关，默认NO；与广告本地禁摇开关共同生效。
@property (atomic, assign) BOOL disableShake;
/// SDK日志总开关，默认YES。
@property (atomic, assign) BOOL logsEnabled;
/// 日志最低级别，Debug默认Debug，Release默认Error；编译期裁剪的日志无法恢复。
@property (atomic, assign) OSETSettingsLogLevel logLevel;
/// 旧NSLog调试通道开关，默认NO；仅Debug产物可输出，受logsEnabled约束，不改变公共Logger级别。
@property (atomic, assign) BOOL debugLogEnabled;
@end

NS_ASSUME_NONNULL_END
