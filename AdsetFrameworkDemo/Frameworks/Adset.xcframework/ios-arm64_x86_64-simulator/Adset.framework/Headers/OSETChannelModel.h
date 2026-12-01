#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/** 渠道初始化参数；复制保存渠道凭据，由渠道校验所需字段。 */
@interface OSETChannelModel : NSObject

#pragma mark - 渠道参数

/// 渠道密钥；未提供时为nil，区别于宿主媒体密钥。
@property (nonatomic, copy, readonly, nullable) NSString *cAppKey;
/// 渠道账户ID；未提供时为nil，区别于宿主媒体账户。
@property (nonatomic, copy, readonly, nullable) NSString *cAppId;
/**
 * 复制渠道凭据并创建初始化参数。
 *
 * @param cAppId 渠道应用ID，可为nil。
 * @param cAppKey 渠道密钥，可为nil。
 * @note 凭据是否必需由具体渠道校验。
 */
+ (instancetype)channelWithCAppId:(nullable NSString *)cAppId cAppKey:(nullable NSString *)cAppKey;
@end

NS_ASSUME_NONNULL_END
