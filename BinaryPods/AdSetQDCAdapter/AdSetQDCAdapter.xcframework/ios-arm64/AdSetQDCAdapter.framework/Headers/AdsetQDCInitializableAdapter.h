#import <OSETSDK/OSETChannelProtocol.h>

NS_ASSUME_NONNULL_BEGIN

/** 渠道初始化和分发入口，链接渠道 Pod 后自动注册。 */
@interface AdsetQDCInitializableAdapter : NSObject <OSETChannelProtocol>
@end

NS_ASSUME_NONNULL_END
