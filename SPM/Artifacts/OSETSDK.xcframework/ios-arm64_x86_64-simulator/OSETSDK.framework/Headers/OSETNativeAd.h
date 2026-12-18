/**
 * OSETNativeAd.h
 * YhsADSProject
 *
 * Created by 熊俊 on 2020/4/28.
 * Copyright © 2020 熊俊. All rights reserved.
 */

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <OSETSDK/OSETBaseAd.h>
@class OSETBaseView;

#import <OSETSDK/OSETDisplayProtocol.h>

NS_ASSUME_NONNULL_BEGIN

/** 模板信息流的加载、渲染和展示事件；由广告实例弱引用代理。 */
@protocol OSETNativeAdDelegate <NSObject>
@optional

/**
 * 信息流加载成功
 * @param native 当前模板信息流加载对象。
 * @param nativeExpressViews 可挂载到宿主界面的模板广告视图数组。
 */
- (void)nativeExpressAdLoadSuccessWithNative:(id)native nativeExpressViews:(NSArray *)nativeExpressViews;

/**
 * 渲染成功
 * @param nativeExpressView 当前模板广告视图。
 */
- (void)nativeExpressAdRenderSuccess:(id)nativeExpressView;

/**
 * 加载失败
 * @param nativeExpressAd 信息流实例
 * @param error 错误信息
 */
- (void)nativeExpressAdFailedToLoad:(id)nativeExpressAd error:(NSError *)error;

/**
 * 信息流渲染失败
 * @param nativeExpressView 当前模板广告视图。
 */
- (void)nativeExpressAdFailedToRender:(id)nativeExpressView;

/**
 * 信息流点击事件
 * @param nativeExpressView 当前模板广告视图。
 */
- (void)nativeExpressAdDidClick:(id)nativeExpressView;

/**
 * 信息流关闭事件
 * @param nativeExpressView 当前模板广告视图。
 */
- (void)nativeExpressAdDidClose:(id)nativeExpressView;


/** 模板信息流视图已曝光。 */
- (void)nativeExpressAdDidExposured:(id)nativeExpressView;

/**
 * 通知模板广告的视频生命周期事件。
 *
 * @param nativeExpressView 当前模板广告视图。
 * @param event 本次视频生命周期事件。
 * @param duration 视频总时长，单位毫秒；未知为0。
 * @param position 当前播放位置，单位毫秒；未知为0。
 * @param error 播放错误；非错误事件可为nil。
 * @note 在主线程回调。
 */
- (void)nativeExpressAd:(id)nativeExpressView videoEvent:(OSETChannelVideoEvent)event duration:(int64_t)duration position:(int64_t)position error:(nullable NSError *)error;

@end

/** 模板信息流广告入口；宿主持有加载对象，并挂载回调提供的广告视图。 */
@interface OSETNativeAd : OSETBaseAd

/// 加载与展示事件接收器，弱引用；宿主负责维持代理生命周期。
@property (nonatomic,weak) id <OSETNativeAdDelegate> delegate;
/// 自动播放时，是否静音。默认 YES。
@property (nonatomic, assign) BOOL videoMuted;
/// 当前批次的模板展示视图，strong 持有可变数组；重新加载或释放广告时清空。
@property (nonatomic,strong) NSMutableArray<OSETBaseView *> *currentArray;
/// 广告目标页的展示控制器，公开属性为弱引用；赋值同步到内部展示参数。
@property (nonatomic, weak)   UIViewController * viewController;

/**
 * 信息流初始化
 * @param slotId 宿主聚合广告位 ID。
 * @param size 广告尺寸，单位为点（pt）。
 * @param rootViewController 用于展示广告目标页的当前控制器。
 */
- (instancetype)initWithSlotId:(NSString *)slotId size:(CGSize)size rootViewController:(UIViewController *)rootViewController;

/** 加载信息流 */
- (void)loadAdData;


@end

NS_ASSUME_NONNULL_END
