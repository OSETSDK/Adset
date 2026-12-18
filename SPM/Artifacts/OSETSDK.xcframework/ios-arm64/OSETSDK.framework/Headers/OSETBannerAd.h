//
//  OSETBannerAd.h
//  YhsADSProject
//
//  Created by 熊俊 on 2020/4/26.
//  Copyright © 2020 熊俊. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <OSETSDK/OSETBaseAd.h>

NS_ASSUME_NONNULL_BEGIN
/** Banner 加载、展示及交互事件；由广告实例弱引用代理。 */
@protocol OSETBannerAdDelegate <NSObject>
@optional

/**
 * Banner 加载并渲染成功。
 * @param bannerView 可由宿主挂载的 OSETBaseView。bounds.size 是交付尺寸，originalAdViewSize 是渠道原始视图尺寸。
 * @param slotId 宿主聚合广告位 ID。
 */
- (void)bannerDidReceiveSuccess:(id)bannerView slotId:(NSString *)slotId;

/**
 * 通知Banner加载失败。
 *
 * @param bannerView 当前Banner广告对象。
 * @param error 本次操作对应的错误。
 */
- (void)bannerLoadToFailed:(id)bannerView error:(NSError *)error;

/** Banner 已点击。 */
- (void)bannerDidClick:(id)bannerView;

/** Banner 已关闭。 */
- (void)bannerDidClose:(id)bannerView;
/** Banner 已曝光；banner 为当前展示的广告视图。 */
- (void)bannerDidExposures:(id)banner;

@end

/** Banner 广告入口；宿主持有至加载及展示结束，并负责挂载成功回调中的视图。 */
@interface OSETBannerAd : OSETBaseAd

/// 加载与展示事件接收器，弱引用；宿主负责维持代理生命周期。
@property (nonatomic,weak) id <OSETBannerAdDelegate> delegate;


/**
 * 使用聚合广告位初始化 Banner 加载对象。
 * @param slotId 宿主聚合广告位 ID。
 * @param rootViewController 当前控制器
 * @param rect Banner 展示区域，单位为点（pt），size 同时作为本次请求尺寸。
 */
- (instancetype)initWithSlotId:(NSString *)slotId
            rootViewController:(UIViewController *)rootViewController
                          rect:(CGRect)rect;

/** 加载并渲染 Banner，通过成功回调交付视图；宿主将视图挂载到界面，无独立 show 方法。 */
-(void)loadAdData;


@end

NS_ASSUME_NONNULL_END
