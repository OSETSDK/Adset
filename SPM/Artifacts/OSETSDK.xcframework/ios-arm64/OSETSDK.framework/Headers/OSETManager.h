/**
 * OSETManager.h
 * YhsADSProject
 *
 * Created by 熊俊 on 2019/10/29.
 * Copyright © 2019 熊俊. All rights reserved.
 */

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <OSETSDK/OSETAdType.h>
@class CLLocation;

NS_ASSUME_NONNULL_BEGIN

/** 聚合SDK入口，提供初始化、状态查询和运行设置。 */
@interface OSETManager : NSObject
/// 进程共享禁摇动开关，默认NO，可在初始化前后设置。
@property (nonatomic, assign) BOOL disableShake;
/// 接入方设置的个性化广告开关，默认YES。
@property (nonatomic, assign) BOOL isEnablePersonalAds;
/// 是否允许SDK主动获取系统定位，默认YES；不发起权限申请。
@property (nonatomic, assign) BOOL isEnableLocation;
/// 接入方提供的位置；禁止主动采集时使用，nil时使用零坐标。
@property (nonatomic, copy, nullable) CLLocation *location;

/** 返回进程内共享的聚合 SDK 管理实例。 */
+ (instancetype)shareInstance;

/**
 * SDK初始化
 *
 * @param mAppId 宿主聚合媒体账户 ID。
 */
+ (void)configure:(NSString *)mAppId;

/**
 * 在主线程启动聚合SDK初始化，本地准备完成即交付结果，有无缓存均不等待网络配置。
 * @param mAppId 宿主聚合媒体账户标识，不能为空；进行中不同账户返回错误，成功后沿用首次账户与配置。
 * @param completion 可空；success为YES表示本地服务就绪；配置异步刷新，广告能否加载由广告请求结果决定。
 * @note 同账户进行中的请求合并；成功后同账户直接成功，首次失败后可重试。
 */
+ (void)configureWithAppId:(NSString *)mAppId
                completion:(void (^ _Nullable)(BOOL success, NSError *_Nullable error))completion;

/** 同步返回聚合SDK发行版本；读取公共版本常量，不依赖初始化。 */
+ (NSString *)version;

/** 打开旧 NSLog 调试开关；仅Debug产物可输出，且受 OSETSettings.logsEnabled 总开关约束。 */
+ (void)openDebugLog;

/** 返回聚合SDK本地服务是否已就绪，不要求已有网络配置，不判断广告加载或展示状态。 */
+ (BOOL)checkConfigure;
/**
 * 设置程序化广告推荐开关，默认开启；聚合与独立奇点入口共享此进程内状态。
 * @param enabled 是否推荐程序化广告；支持初始化前或初始化后设置，后续请求读取最新值。
 */
+ (void)setProgramRecommendState:(BOOL)enabled;

/**
 * 按广告位配置顺序返回首个非空竞价 token。
 * @param posId 宿主聚合广告位 ID。
 * @param adType 使用 OSETAdType 定义的五类有效广告类型。
 * @return 未初始化、无匹配渠道或渠道不支持时返回空字符串。
 */
+ (NSString *)getBiddingTokenWithPosId:(NSString *)posId adType:(OSETAdType)adType;

/**
 * 设置后续日志使用的宿主用户标识，复制保存到共享初始化参数。
 * @param uid 用户唯一标识符
 */
+ (void)configureLogsWithUid:(NSString *)uid;


@end

NS_ASSUME_NONNULL_END
