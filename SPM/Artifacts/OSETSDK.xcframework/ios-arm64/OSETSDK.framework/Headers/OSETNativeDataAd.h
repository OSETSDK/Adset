//
//  OSETNativeDataAd.h
//  YhsADSProject
//
//  Created by Shens on 22/5/2025.
//

#import <OSETSDK/OSETBaseAd.h>
#import <OSETSDK/OSETNativeDataAdObject.h>
#import <UIKit/UIKit.h>
NS_ASSUME_NONNULL_BEGIN
/** 自渲染信息流素材的加载结果；由广告实例弱引用代理。 */
@protocol OSETNativeDataAdDelegate <NSObject>
@optional

/**
 * 信息流加载成功
 * @param nativeDataAd 当前自渲染信息流加载对象。
 * @param nativeDataObjects 本次加载得到的自渲染素材数组。
 */
- (void)nativeDataAdLoadSuccessWithNative:(id)nativeDataAd nativeDataObjects:(NSArray<OSETNativeDataAdObject *> * _Nullable)nativeDataObjects;

/**
 * 加载失败
 * @param nativeDataAd 信息流实例
 * @param error 错误信息
 */
- (void)nativeDataAdFailedToLoad:(id)nativeDataAd error:(NSError *)error;

@end


/** 自渲染信息流加载入口；加载结果交付素材，由宿主创建并持有渲染器完成展示。 */
@interface OSETNativeDataAd : OSETBaseAd

/// 素材加载结果接收器，弱引用；宿主负责维持代理生命周期。
@property (nonatomic,weak) id <OSETNativeDataAdDelegate> delegate;
/// 广告目标页的展示控制器，公开属性为弱引用；赋值同步到内部展示参数及已加载广告。
@property (nonatomic, weak)   UIViewController * viewController;

/**
 * 信息流初始化
 * @param slotId 宿主聚合广告位 ID。
 * @param size 本次请求的广告尺寸，单位为点（pt）。
 * @param rootViewController 用于展示广告目标页的当前控制器。
 */
- (instancetype)initWithSlotId:(NSString *)slotId size:(CGSize)size rootViewController:(UIViewController *)rootViewController;
/** 加载信息流 */
- (void)loadAdData;


@end

NS_ASSUME_NONNULL_END
