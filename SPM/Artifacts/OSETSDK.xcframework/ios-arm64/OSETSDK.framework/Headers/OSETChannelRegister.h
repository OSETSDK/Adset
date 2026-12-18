#import <Foundation/Foundation.h>
#import <OSETSDK/OSETChannelProtocol.h>

NS_ASSUME_NONNULL_BEGIN

/** 聚合持有渠道加载类；注册表默认登记奇点，进程内持续保存适配器登记的类映射，不持有渠道实例。 */
@interface OSETChannelRegister : NSObject
/** 返回默认内置渠道标识，不触发渠道初始化。 */
+ (NSString *)defaultChannelIdentifier;
/**
 * 注册实现现有渠道协议的加载类，同名相同类重复注册不改变映射。
 * @param channelClass 真实的 Objective-C 类，需声明遵守 OSETChannelProtocol 并提供两个必需类方法。
 * @param consumerType 渠道名或别名；去除首尾空白并转为小写，不允许空名或内部空白、控制字符。
 * @note 无效注册或同名不同类注册会被拒绝并记录日志，原有映射保持不变；别名无需等于 channelIdentifier。
 */
+ (void)registerChannelClass:(Class<OSETChannelProtocol>)channelClass consumerType:(NSString *)consumerType;
/**
 * 查询规范化渠道名对应的加载类。
 * @param consumerType 渠道名或别名，使用与注册相同的名称规范化规则。
 * @return 已注册的加载类；名称无效或尚未注册时返回 Nil。
 */
+ (nullable Class<OSETChannelProtocol>)channelClassForConsumerType:(NSString *)consumerType;
@end

NS_ASSUME_NONNULL_END
