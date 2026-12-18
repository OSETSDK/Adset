//
//  OSETCustomerToSplashAdapter.h
//
//

#import <Foundation/Foundation.h>
#import "OSETCustomAdapterCommonHeader.h"

NS_ASSUME_NONNULL_BEGIN

@interface OSETCustomerToSplashAdapter :OSETCustomBaseAdapter<ATBaseSplashAdapterProtocol>
@property (nonatomic, strong) UIView * containerView;

@end

NS_ASSUME_NONNULL_END
