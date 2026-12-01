#import <Foundation/Foundation.h>
#import <Adset/OSETAdConfig.h>

NS_ASSUME_NONNULL_BEGIN

/** 渠道广告对象，提供展示就绪状态和原始报价。 */
@protocol OSETAdProtocol <NSObject>
/// 渠道广告当前是否就绪；具体有效性由渠道实现判断，不代表已经展示。
@property (nonatomic, assign, readonly, getter=isReady) BOOL ready;
/// 渠道返回的原始eCPM，单位分。
@property (nonatomic, assign, readonly) NSInteger ecpm;
/** 返回渠道提供的有效报价。 */
- (double)effectivePrice;

@optional
/** 返回渠道响应的请求标识；未知时返回nil或空串。 */
- (nullable NSString *)getReqId;
/**
 * 向渠道广告传递外部聚合竞胜结果。
 *
 * @param winPrice 外部竞胜价，整数eCPM，单位分。
 * @param secondPrice 外部二价，整数eCPM，单位分。
 * @note 适配器转交原渠道SDK，不回调宿主代理。
 */
- (void)successResultWithWinPrice:(NSInteger)winPrice secondPrice:(NSInteger)secondPrice;

/**
 * 向渠道广告传递外部聚合竞败结果及胜者信息。
 *
 * @param reason 竞败原因，使用OSETBiddingFailureReason定义的文档协议码1～5。
 * @param winnerNetwork 外部竞胜渠道名称，可为nil。
 * @param winnerPrice 外部竞胜价，整数eCPM，单位分。
 * @note 适配器按语义映射原渠道失败原因，不直接透传原渠道枚举。
 */
- (void)failureResultWithReason:(OSETBiddingFailureReason)reason winnerAdNetwork:(nullable NSString *)winnerNetwork winnerPrice:(NSInteger)winnerPrice;
@end

NS_ASSUME_NONNULL_END
