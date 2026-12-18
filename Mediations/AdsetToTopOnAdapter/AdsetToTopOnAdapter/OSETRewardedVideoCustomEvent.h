//
//  OSETRewardedVideoCustomEvent.h
//
//

#import <UIKit/UIKit.h>
#import "OSETCustomAdapterCommonHeader.h"
NS_ASSUME_NONNULL_BEGIN

@interface OSETRewardedVideoCustomEvent :  NSObject<OSETRewardVideoAdDelegate>

/// 广告状态回调桥，销毁广告时清空。
@property (nonatomic, strong, nullable) ATRewardedAdStatusBridge * adStatusBridge;

@end

NS_ASSUME_NONNULL_END
