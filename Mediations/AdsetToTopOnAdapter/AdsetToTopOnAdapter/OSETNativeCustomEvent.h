//
//  OSETNativeCustomEvent.h
//
//

#import <UIKit/UIKit.h>
#import "OSETCustomAdapterCommonHeader.h"
NS_ASSUME_NONNULL_BEGIN

@interface OSETNativeCustomEvent :NSObject<OSETNativeAdDelegate,OSETNativeDataAdDelegate,OSETNativeAdRendererDelegate>

/// 广告状态回调桥，销毁广告时清空。
@property (nonatomic, strong, nullable) ATNativeAdStatusBridge *adStatusBridge;

@property (nonatomic, strong) ATAdMediationArgument *adMediationArgument;

/// 当前交付素材对应的竞价对象。
@property (nonatomic, strong, nullable) id biddingAd;

@end

NS_ASSUME_NONNULL_END
