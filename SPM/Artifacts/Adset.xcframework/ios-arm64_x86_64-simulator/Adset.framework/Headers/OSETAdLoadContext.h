#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <Adset/OSETAdType.h>

NS_ASSUME_NONNULL_BEGIN

/** 单次渠道加载参数；字符串复制保存，复制上下文时保留本次参数。 */
@interface OSETAdLoadContext : NSObject <NSCopying>
/// 媒体应用ID，默认空串。
@property (nonatomic, copy) NSString *mAppId;
/// 渠道应用ID，默认空串。
@property (nonatomic, copy) NSString *cAppId;
/// 渠道密钥，默认空串。
@property (nonatomic, copy) NSString *cAppKey;
/// 媒体广告位ID。
@property (nonatomic, copy) NSString *posId;
/// 渠道广告位ID。
@property (nonatomic, copy) NSString *slotId;
/// 本次素材请求地址。
@property (nonatomic, copy) NSString *apiURL;
/// 本次加载的广告类型，默认未知；显式设置后按协议原值传递。
@property (nonatomic, assign) OSETAdType adType;
/// 信息流渲染方式；YES 使用资源数据自渲染，NO 使用模板渲染。
@property (nonatomic, assign) BOOL useResource;
/// 广告展示尺寸，单位为点（pt）。
@property (nonatomic, assign) CGSize adSize;
/// 渠道加载超时配置，单位秒，默认15；奇点素材HTTP请求使用本次加载快照，独立宿主可显式设置。
@property (nonatomic, assign) NSTimeInterval timeout;
/// 资源自渲染信息流视频的初始自动播放开关，默认 YES；加载完成后应用到素材。
@property (nonatomic, assign) BOOL autoPlay4Resource;
/// 位级初始声音配置；1静音、0有声，默认1。
@property (nonatomic, assign) NSInteger soundType;
/// 开屏展示倒计时，单位秒，默认5。
@property (nonatomic, assign) NSInteger splashCountdown;
@end

NS_ASSUME_NONNULL_END
