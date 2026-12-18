//
//  OSETSplashCustomEvent.h
//
//

#import "OSETCustomAdapterCommonHeader.h"

NS_ASSUME_NONNULL_BEGIN

@interface OSETSplashCustomEvent : NSObject<OSETSplashAdDelegate>
/// 广告状态回调桥，销毁广告时清空。
@property (nonatomic, strong, nullable) ATSplashAdStatusBridge * adStatusBridge;

@property (nonatomic, strong,nullable) UIView *splashView;

@property (nonatomic, strong,nullable) UIView *containerView;
@end

NS_ASSUME_NONNULL_END
