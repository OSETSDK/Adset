#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/** 外部聚合竞败原因，与素材监测__LOSE_REASON__的协议码1～5一一对应。 */
typedef NS_ENUM(NSInteger, OSETBiddingFailureReason) {
    /** 比竞价广告的价格低。 */
    OSETBiddingFailureReasonLowBid = 1,
    /** 竞价超时，包括长时间未收到竞价结果通知。 */
    OSETBiddingFailureReasonTimeout = 2,
    /** 广告缓存过期。 */
    OSETBiddingFailureReasonExpired = 3,
    /** 比普通常规广告的价格低，包括媒体自身底价。 */
    OSETBiddingFailureReasonBelowFloorPrice = 4,
    /** 其他原因；缺失或无效输入统一使用此值。 */
    OSETBiddingFailureReasonOther = 5
};

/** 宿主媒体广告位ID，缺失时从当前模型补全；不等于渠道广告位ID。 */
FOUNDATION_EXPORT NSString * const OSETBiddingInfoAdSpotIdKey;
/** 竞胜渠道名称；竞败时表示外部胜者，不覆盖本广告源。 */
FOUNDATION_EXPORT NSString * const OSETBiddingInfoBiddingNetworkKey;
/** 外部竞胜价，竞败时为胜者价；整数eCPM，单位分，不应用SDK折扣。 */
FOUNDATION_EXPORT NSString * const OSETBiddingInfoBiddingPriceKey;
/** 竞胜方价格，竞败日志 win_price 使用；double，单位分，未传按0上报。 */
FOUNDATION_EXPORT NSString * const OSETBiddingInfoWinPriceKey;
/** 竞败原因，使用OSETBiddingFailureReason的1～5整数或数字字符串；缺失、非整数及范围外值归Other=5，不接收旧SDK或第三方原因枚举。 */
FOUNDATION_EXPORT NSString * const OSETBiddingInfoLossReasonKey;
/** 扩展信息，支持NSString、NSNumber及可JSON序列化的NSDictionary/NSArray，按字符串上报。 */
FOUNDATION_EXPORT NSString * const OSETBiddingInfoExtraKey;

NS_ASSUME_NONNULL_END
