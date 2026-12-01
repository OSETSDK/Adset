//
//  OSETShakeView.h
//  YhsADSProject
//
//  Created by Shens on 10/6/2025.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/** 自渲染广告的运动或点击提示视图；创建时隐藏，由渲染器控制显隐并持有。 */
@interface OSETShakeView : UIView
/// 交互提示文案标签；由本视图布局。
@property (nonatomic, strong) UILabel * tipsLabel;
/// 摇动手机图标；隐藏时不占用提示文案布局空间。
@property (nonatomic, strong) UIImageView * shakeImageView;
/** 在提示和图标均可见时启动循环旋转动画，替换同名旧动画。 */
- (void)startRotationShakeAnimation;
@end

NS_ASSUME_NONNULL_END
