#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <OSETSDK/OSETAdProtocol.h>

NS_ASSUME_NONNULL_BEGIN

/** 渠道展示事件；适配器负责将原SDK事件转换，聚合层在主队列转发。 */
typedef NS_ENUM(NSInteger, OSETChannelAdEvent) {
    OSETChannelAdEventExposure,
    OSETChannelAdEventClick,
    OSETChannelAdEventClose,
    OSETChannelAdEventRenderError,
    OSETChannelAdEventCached = 8,
    OSETChannelAdEventCacheError,
    OSETChannelAdEventDetailClosed
};
/** 事件附带当前视图和错误；无对应数据时为空，适配器copy持有，不得强捕获宿主。 */
typedef void (^OSETChannelAdEventHandler)(OSETChannelAdEvent event, UIView *_Nullable view, NSError *_Nullable error);
/** 渠道原始奖励结果；verify不隐含额外服务端验奖，rewardType保留渠道整数，extra可空。适配器copy持有接收器，不得强捕获宿主。 */
typedef void (^OSETChannelRewardHandler)(BOOL verify, NSInteger rewardType, NSDictionary<NSString *, id> *_Nullable extra);
/** 视频生命周期事件；适配器仅按真实播放器状态发送，进度单位毫秒。 */
typedef NS_ENUM(NSInteger, OSETChannelVideoEvent) {
    OSETChannelVideoEventStart,
    OSETChannelVideoEventPause,
    OSETChannelVideoEventResume,
    OSETChannelVideoEventComplete,
    OSETChannelVideoEventError,
    OSETChannelVideoEventProgress
};
/** copy 持有的事件接收器；duration/position 单位毫秒，未知为0，错误仅在失败时提供。 */
typedef void (^OSETChannelVideoEventHandler)(OSETChannelVideoEvent event, int64_t duration, int64_t position, NSError *_Nullable error);
@class OSETNativeDataAdObject;

/**
 * 第三方广告统一展示契约，对齐安卓加载对象持有展示和交互接口的分工。
 * 适配器持有原SDK广告，弱引用宿主；只在被选胜后绑定事件及展示，淘汰时由destroy释放。
 * 各格式必须实现对应方法：Banner/模板render、开屏/插屏/激励show、自渲染素材与注册/解绑。
 */
@protocol OSETDisplayProtocol <OSETAdProtocol>
/** 绑定当前展示事件接收器；copy保存，解绑自渲染时设为nil。 */
- (void)setOsetEventHandler:(nullable OSETChannelAdEventHandler)handler;
@optional
/** 绑定专用视频事件接收器，copy保存；视频渠道须从此入口发送真实状态及毫秒进度，解绑设为nil，不得强捕获宿主。 */
- (void)setOsetVideoEventHandler:(nullable OSETChannelVideoEventHandler)handler;
/** 绑定激励奖励结果，copy保存；激励渠道必须实现并只从此入口交付奖励，不代填默认奖励结果。 */
- (void)setOsetRewardHandler:(nullable OSETChannelRewardHandler)handler;
/**
 * 渲染胜出的Banner或模板广告。
 *
 * @param controller 用于本次广告展示的控制器。
 * @param completion 返回可挂载广告视图或渲染错误的回调。
 * @note 只渲染当前胜出广告，不重新发起竞价。
 */
- (void)renderWithRootViewController:(nullable UIViewController *)controller completion:(void (^)(UIView *_Nullable view, NSError *_Nullable error))completion;
/**
 * 展示开屏、插屏或激励广告。
 *
 * @param controller 用于本次广告展示的控制器。
 * @param container 开屏使用的展示窗口；其他格式可为空。
 * @param bottomView 开屏底部品牌视图，其他格式可为空。
 */
- (void)showFromRootViewController:(nullable UIViewController *)controller containerView:(nullable UIView *)container bottomView:(nullable UIView *)bottomView;
/** 提供可用于自渲染展示及交互的素材对象；普通素材查询快照不能用于此入口。 */
- (OSETNativeDataAdObject *)nativeMaterial;
/** 渠道原生媒体视图，由渠道持有；视频控制留在原SDK中。 */
- (nullable UIView *)mediaView;
/** 开始或恢复渠道自渲染视频。 */
- (void)startVideo;
/** 暂停渠道自渲染视频。 */
- (void)pauseVideo;
/**
 * 注册宿主自渲染容器及交互视图。
 *
 * @param container 宿主自渲染广告容器。
 * @param clickableViews 允许响应广告点击的视图数组。
 * @param closeView 关闭按钮视图，可为nil。
 * @param controller 展示广告目标页的控制器，可为nil。
 * @note 重复注册应移除旧绑定并保留广告状态。
 */
- (void)registerContainerView:(UIView *)container clickableViews:(NSArray<UIView *> *)clickableViews closeView:(nullable UIView *)closeView rootViewController:(nullable UIViewController *)controller;
/** 解除自渲染视图绑定及采集，不销毁已加载广告。 */
- (void)unregisterContainerView;
/** 返回渠道激励缓存状态，非视频按资源就绪口径。 */
- (BOOL)isVideoCached;
/** 胜出并交付loaded后预取激励资源，经事件接收器通知缓存结果。 */
- (void)prepareVideoCache;
@end

NS_ASSUME_NONNULL_END
