#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <OSETSDK/OSETAdLoadContext.h>
#import <OSETSDK/OSETAdProtocol.h>
#import <OSETSDK/OSETChannelModel.h>

NS_ASSUME_NONNULL_BEGIN

/** 加载结果回调；成功返回广告对象，失败返回错误，后续渲染与展示通过广告对象执行。 */
typedef void (^OSETChannelLoadCompletion)(id<OSETAdProtocol> _Nullable ad, NSError *_Nullable error);

/** 渠道初始化与广告加载接口。 */
@protocol OSETChannelProtocol <NSObject>

#pragma mark - 初始化相关

/** 返回渠道注册标识。 */
+ (NSString *)channelIdentifier;
/** 同步返回渠道适配层的发行版本，不依赖初始化。 */
+ (NSString *)channelVersion;
/**
 * 应用渠道参数并执行初始化。
 * @param config 渠道初始化参数，由具体渠道校验。
 * @param completion 可空；异步在主线程交付一次结果，成功为YES及nil错误，失败为NO及非空错误。
 * @note 允许任意线程调用；合并初始化的失败结果可用 OSETChannelSharedInitializationFailure 标记后交付给所有等待者。
 *       回调前可查询成功状态，nil回调仍执行初始化，失败不撤销已有有效初始化。
 */
+ (void)configWithContext:(OSETChannelModel *)config
               completion:(void (^ _Nullable)(BOOL success, NSError *_Nullable error))completion;
/** 同步查询SDK准备状态，不触发初始化；不证明指定账户匹配或单个广告可展示。 */
+ (BOOL)isInitialized;

#pragma mark - 广告相关

/**
 * 发起一次广告加载。
 * @param context 本次加载参数。
 * @param completion 加载结果回调，广告对象和错误的含义见 OSETChannelLoadCompletion。
 */
+ (void)loadAdWithContext:(OSETAdLoadContext *)context completion:(OSETChannelLoadCompletion)completion;

@optional
/** 同步返回实际渠道 SDK 的版本，读取不到时返回空值，不触发初始化。 */
+ (nullable NSString *)channelSDKVersion;
/** 同步读取竞价token；不支持时返回空字符串或不实现。 */
+ (NSString *)getBiddingTokenWithContext:(OSETAdLoadContext *)context;
@end

#define OSET_CHANNEL_SHARED_INIT_FAILURE 1

/** 为多方共用的初始化失败创建带标记的结果，保留原错误信息。 */
NS_INLINE NSError * _Nullable OSETChannelSharedInitializationFailure(NSError * _Nullable error, NSUInteger callbackCount) {
    if (!error || callbackCount < 2) return error;
    NSMutableDictionary *info = [NSMutableDictionary dictionaryWithDictionary:error.userInfo ?: @{}];
    if (!info[NSLocalizedDescriptionKey]) info[NSLocalizedDescriptionKey] = error.localizedDescription;
    NSError *sharedError = [NSError errorWithDomain:error.domain code:error.code userInfo:info];
    objc_setAssociatedObject(sharedError, NSSelectorFromString(@"oset_sharedInitializationFailure"), @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return sharedError;
}

/** 指示此失败已经由一个真实初始化尝试交给多个回调。 */
NS_INLINE BOOL OSETChannelInitializationFailureIsShared(NSError *error) {
    return objc_getAssociatedObject(error, NSSelectorFromString(@"oset_sharedInitializationFailure")) != nil;
}

NS_ASSUME_NONNULL_END
