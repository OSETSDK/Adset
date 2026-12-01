//
//  OSETInterstitialAd.h
//  YhsADSProject
//
//  Created by 熊俊 on 2020/4/27.
//  Copyright © 2020 熊俊. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <Adset/OSETBaseAd.h>
#import <Adset/OSETNativeDataAdObject.h>
NS_ASSUME_NONNULL_BEGIN

/** 插屏加载、曝光及交互事件；由广告实例弱引用代理。 */
@protocol OSETInterstitialAdDelegate <NSObject>
@optional

/**
 * 插屏加载成功
 * @param interstitialAd 插屏实例
 * @param slotId 宿主聚合广告位 ID。
 */
- (void)interstitialDidReceiveSuccess:(id)interstitialAd slotId:(NSString *)slotId;

/**
 * 通知插屏加载失败。
 *
 * @param interstitialAd 当前插屏广告实例。
 * @param error 本次操作对应的错误。
 */
- (void)interstitialLoadToFailed:(id)interstitialAd error:(NSError *)error;

/** 插屏点击 */
- (void)interstitialDidClick:(id)interstitialAd;

/** 插屏关闭 */
- (void)interstitialDidClose:(id)interstitialAd;
/** 插屏关闭落地页 */
- (void)interstitialCloseTarget:(id)interstitialAd;
/** 插屏广告已曝光。 */
- (void)interstitialExposured:(id)interstitialAd;
@end

/** 插屏广告入口；宿主持有至加载及展示结束，加载成功后调用展示方法。 */
@interface OSETInterstitialAd : OSETBaseAd

/// 加载与展示事件接收器，弱引用；宿主负责维持代理生命周期。
@property (nonatomic,weak) id <OSETInterstitialAdDelegate> delegate;
/// 按广告位disc_ratio折算的eCPM，单位分，四舍五入为整数；加载成功后可读，初始值为-1。
@property(nonatomic,readonly,assign)NSInteger eCPM;
/** 返回当前广告是否仍有效且可以展示；建议在展示前查询。 */
- (BOOL)isAdValid;

/**
 * 返回本轮已加载的普通素材快照，仅素材返回开关为1时提供；过期素材的 ready 为 NO。
 * @return 独立素材快照，不能用于自渲染注册；加载中、加载失败或未允许返回时为 nil。
 * @note 展示或关闭后仍可查询；快照 ready 仅表示查询时有效性，不代表可再次展示。
 */
- (nullable OSETNativeDataAdObject *)getMaterialData;
/**
 * 插屏初始化
 * @param slotId 宿主聚合广告位 ID。
 */
- (instancetype)initWithSlotId:(NSString *)slotId;

/** 发起插屏广告加载，通过代理通知结果。 */
- (void)loadInterstitialAdData;

/**
 * 展示已加载的插屏广告。
 * @param rootViewController 当前控制器
 */
- (void)showInterstitialFromRootViewController:(UIViewController *)rootViewController;

@end

NS_ASSUME_NONNULL_END
