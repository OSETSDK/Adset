//
//  OSETNativeAdRenderer.h
//  YhsADSProject
//
//  Created by Shens on 2025/6/10.
//

#import <UIKit/UIKit.h>
#import <OSETSDK/OSETNativeDataAdObject.h>


#import <OSETSDK/OSETDisplayProtocol.h>

NS_ASSUME_NONNULL_BEGIN

@class OSETNativeAdRenderer;

/** 自渲染广告的曝光、交互及视频事件；由渲染器弱引用代理。 */
@protocol OSETNativeAdRendererDelegate <NSObject>

@optional
/** 广告曝光回调 */
- (void)OSETNativeAdRendererWillExpose:(OSETNativeAdRenderer *)renderer;

/** 通知宿主素材绑定或渲染失败，宿主可移除展示并重新加载广告。 */
- (void)OSETNativeAdRenderer:(OSETNativeAdRenderer *)renderer didFailToRenderWithError:(NSError *)error;

/** 广告点击回调 */
- (void)OSETNativeAdRendererDidClick:(OSETNativeAdRenderer *)renderer;

/** 广告关闭回调 */
- (void)OSETNativeAdRendererDidClose:(OSETNativeAdRenderer *)renderer;

/** 广告详情页关闭回调 */
- (void)OSETNativeAdRendererDetailViewClosed:(OSETNativeAdRenderer *)renderer;

/**
 * 通知自渲染广告的视频生命周期事件。
 *
 * @param renderer 当前自渲染广告渲染器。
 * @param event 本次视频生命周期事件。
 * @param duration 视频总时长，单位毫秒；未知为0。
 * @param position 当前播放位置，单位毫秒；未知为0。
 * @param error 播放错误；非错误事件可为nil。
 * @note 在主线程回调。
 */
- (void)OSETNativeAdRenderer:(OSETNativeAdRenderer *)renderer videoEvent:(OSETChannelVideoEvent)event duration:(int64_t)duration position:(int64_t)position error:(nullable NSError *)error;

@end

/** 自渲染展示与交互协调器；宿主在广告展示期间持有，结束时注销素材绑定。 */
@interface OSETNativeAdRenderer : NSObject

/// 当前绑定的自渲染素材；应通过注册容器方法建立完整展示及交互绑定。
@property (nonatomic, strong, nullable) OSETNativeDataAdObject *dataObject;

/// 视频媒体视图，strong 持有并按需创建；宿主负责布局，注销时移出父视图并释放。
@property (nonatomic, strong, nullable) UIView *mediaView;

/// 摇动或热区提示视图；可由宿主提供，未提供时按素材配置按需生成默认视图，注销时移除。
@property (nonatomic, strong, nullable) UIView *shakeView;

/// 展示与交互事件接收器，弱引用；宿主负责维持代理生命周期。
@property (nonatomic, weak) id<OSETNativeAdRendererDelegate> delegate;

/// 广告目标页的展示控制器，弱引用，通常设置为当前控制器。
@property (nonatomic, weak) UIViewController *viewController;

/** 检查当前已注册容器的可见性；未绑定素材或容器时返回 NO。 */
- (BOOL)checkVisibility;

#pragma mark - 容器视图注册
/**
 * 注册广告容器视图和广告数据对象
 * 这是第一步，必须先调用此方法设置容器和广告数据
 *
 * @param containerView 广告容器视图，广告内容将展示在此视图内
 * @param dataObject 广告数据对象，必传字段
 * @note 调用前应确认 dataObject.isAdValid 为 YES；普通素材查询快照不可注册。
 */
- (void)registerContainerView:(UIView *)containerView
              withDataObject:(OSETNativeDataAdObject *)dataObject;

#pragma mark - 可点击视图注册
/**
 * 注册可点击的视图数组
 * 这是第二步，设置哪些视图可以响应广告点击事件
 *
 * @param clickableViews 可点击的视图数组，此数组内的广告元素才可以响应广告对应的点击事件
 * @warning 需要在registerContainerView:withDataObject:之后调用
 */
- (void)registerClickableViews:(NSArray<UIView *> *)clickableViews;

/**
 * 注册普通点击区及其中的按钮区域。
 *
 * @param clickableViews 允许响应广告点击的视图数组。
 * @param creativeViews 按按钮区域上报的创意视图；空数组表示全部使用普通点击区域。
 * @note 按实际触点判断普通区和按钮区。
 */
- (void)registerClickableViews:(NSArray<UIView *> *)clickableViews creativeViews:(NSArray<UIView *> *)creativeViews;


#pragma mark - 关闭按钮注册
/**
 * 注册关闭按钮
 * 这是第三步，可选步骤，设置关闭按钮用于关闭广告
 *
 * @param closeView 关闭按钮视图，点击后会触发关闭回调并注销广告
 * @warning 需要在registerContainerView:withDataObject:之后调用
 */
- (void)registerCloseView:(UIView *)closeView;

#pragma mark - 媒体视图绑定


#pragma mark - 注销方法
/**
 * 解除当前素材的展示绑定，停止监测并移除媒体及摇动提示视图。
 * 当广告不再展示时调用；清理本渲染器持有的素材和交互资源，不销毁宿主持有的素材对象。
 */
- (void)unregisterDataObject;

@end

NS_ASSUME_NONNULL_END
