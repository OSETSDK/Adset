//
//  OSETSplashAd.h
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

/** 开屏加载、展示和关闭事件；由广告实例弱引用代理。 */
@protocol OSETSplashAdDelegate <NSObject>
@optional

/**
 * 开屏加载成功
 * @param splashAd 开屏实例
 * @param slotId 宿主聚合广告位 ID。
 */
- (void)splashDidReceiveSuccess:(id)splashAd slotId:(NSString *)slotId;

/**
 * 通知开屏加载失败。
 *
 * @param splashAd 当前开屏广告实例。
 * @param error 加载失败原因。
 */
- (void)splashLoadToFailed:(id)splashAd error:(NSError *)error;

/** 开屏广告已曝光。 */
- (void)splashAdExposured:(id)splashAd;
/**
 * 通知开屏展示失败。
 *
 * @param splashAd 当前开屏广告实例。
 * @param error 展示失败原因。
 */
- (void)splashAdExposuredToFailed:(id)splashAd error:(NSError *)error;

/** 开屏点击 */
- (void)splashDidClick:(id)splashAd;

/** 开屏关闭。未实现下面带 closeType 的方法时走这个。 */
- (void)splashDidClose:(id)splashAd;

/**
 * 通知开屏关闭及关闭原因。
 *
 * @param splashAd 当前开屏广告实例。
 * @param closeType 关闭原因：1跳过、2倒计时结束、3点击跳转；渠道无法区分时为0。
 * @note 实现本方法时不再回调splashDidClose:，两个关闭方法互斥。
 */
- (void)splashDidClose:(id)splashAd closeType:(NSInteger)closeType;
/** 开屏将要关闭 */
- (void)splashWillClose:(id)splashAd;
/** 广告详情页或落地页已关闭。 */
- (void)splashCloseTarget:(id)splashAd;

@end

/** 开屏广告入口；宿主持有至加载及展示结束，加载与展示分别调用。 */
@interface OSETSplashAd : OSETBaseAd

/// 加载与展示事件接收器，弱引用；宿主负责维持代理生命周期。
@property (nonatomic,weak) id <OSETSplashAdDelegate> delegate;
/// 按广告位disc_ratio折算的eCPM，单位分，四舍五入为整数；加载成功后可读，初始值为-1。
@property(nonatomic,readonly,assign)NSInteger eCPM;
/// 底部品牌视图；赋值时生成深拷贝并 strong 持有该副本。
@property (nonatomic, strong)   UIView * bottomView;

/// 用于展示开屏的窗口，并同步到内部展示参数。
@property (nonatomic, strong)   UIWindow * window;


/// 开屏加载背景图片；加载前设置，仅支持该能力的渠道生效。
@property (nonatomic, strong) UIImage *backgroundImage;

/// 开屏加载背景色；加载前设置，仅支持该能力的渠道生效。
@property (nonatomic, copy) UIColor *backgroundColor;

/**
 * 开屏初始化
 * @param slotId 宿主聚合开屏广告位 ID。
 * @param window 展示开屏的窗口，由内部展示参数持有。
 * @param bottomView 底部品牌视图，内部保存其深拷贝。
 */
- (instancetype)initWithSlotId:(NSString *)slotId
                        window:(UIWindow *)window
                    bottomView:(UIView *)bottomView;


/** 加载开屏广告，通过代理通知结果，展示需另行调用 showSplashAd。 */
- (void)loadSplashAd;
/** 在已配置窗口中展示已加载的开屏广告；应在加载成功后调用。 */
-(void)showSplashAd;

/**
 * 更新窗口及底部品牌视图后展示已加载的开屏广告。
 * @param window 展示窗口，不能为空。
 * @param bottomView 底部品牌视图，内部保存其深拷贝。
 */
-(void)showSplashAdWithWindow:(UIWindow *)window bottomView:(UIView *)bottomView;

/** 返回当前广告是否仍有效且可以展示；建议在展示前查询。 */
- (BOOL)isAdValid;

/**
 * 返回本轮已加载的普通素材快照，仅素材返回开关为1时提供；过期素材的 ready 为 NO。
 * @return 独立素材快照，不能用于自渲染注册；加载中、加载失败或未允许返回时为 nil。
 * @note 关闭广告后仍可查询；已返回的快照不随重新加载或广告实例释放改变。
 */
- (nullable OSETNativeDataAdObject *)getMaterialData;

@end

NS_ASSUME_NONNULL_END
