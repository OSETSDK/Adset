#import <Foundation/Foundation.h>
#import <Adset/OSETAdLoadContext.h>
#import <Adset/OSETAdProtocol.h>
#import <Adset/OSETChannelModel.h>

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
 * @note 允许任意线程调用；回调前可查询成功状态，nil回调仍执行初始化，失败不撤销已有有效初始化。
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
/** 同步读取竞价token；不支持时返回空字符串或不实现。 */
+ (NSString *)getBiddingTokenWithContext:(OSETAdLoadContext *)context;
@end

NS_ASSUME_NONNULL_END
