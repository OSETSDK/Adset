//
//  OSETCustomerGmInitAdapter.m
//
//  Copyright © 2025 bytedance. All rights reserved.
//

#import "OSETCustomerGmInitAdapter.h"
#import <BUAdSDK/BUMPrivacyConfig.h>
#import <OSETSDK/OSETSDK.h>
@interface OSETCustomerGmInitAdapter ()
/// 新初始化开始后忽略上一轮的迟到回调。
@property (nonatomic, assign) NSUInteger initializationGeneration;
/// 最近一次初始化的结果和耗时，单位为毫秒。
@property (atomic, copy) NSDictionary *initializationInfo;
@end

@implementation OSETCustomerGmInitAdapter

/// 该自定义adapter是基于哪个版本实现的，填写编写时的最新值即可，GroMore会根据该值进行兼容处理
- (BUMCustomAdapterVersion *)basedOnCustomAdapterVersion {
    return BUMCustomAdapterVersion1_1;
}

/** 初始化 OSET SDK，完成后更新 GroMore 可查询的渠道状态。
 * @param initConfig GroMore 下发的 App ID 和其他渠道配置；OSET 初始化仅使用 App ID。
 */
- (void)initializeAdapterWithConfiguration:(BUMSdkInitConfig *_Nullable)initConfig {
    NSString *appId = initConfig.appID;
    NSUInteger generation;
    @synchronized (self) {
        generation = ++self.initializationGeneration;
        self.initializationInfo = nil;
    }
    if (![appId isKindOfClass:NSString.class] || !appId.length) return;

    NSTimeInterval start = NSProcessInfo.processInfo.systemUptime;
    [OSETManager configureWithAppId:appId completion:^(BOOL success, NSError *error) {
        NSInteger duration = (NSInteger)((NSProcessInfo.processInfo.systemUptime - start) * 1000);
        @synchronized (self) {
            if (self.initializationGeneration != generation) return;
            self.initializationInfo = @{@"status": @(success), @"duration": @(duration)};
        }
    }];
}

/// adapter的版本号
- (NSString *_Nonnull)adapterVersion {
    return @"8.0.0.0";
}

/// adn的版本号
- (NSString *_Nonnull)networkSdkVersion {
    return [OSETManager version];
}

/// 隐私权限更新，用户更新隐私配置时触发，初始化方法调用前一定会触发一次
- (void)didRequestAdPrivacyConfigUpdate:(NSDictionary *)config {
    if (![config isKindOfClass:NSDictionary.class]) return;
    // 仅收紧已明确限制的权限，平台未限制也不能替宿主开启。
    if ([config[kBUMPrivacyLimitPersonalAds] isEqual:@1] || [config[kBUMPrivacyForbiddenIDFA] isEqual:@1]) {
        [OSETManager shareInstance].isEnablePersonalAds = NO;
    }
    if ([config[kBUMPrivacyLimitProgrammaticAds] isEqual:@1]) [OSETManager setProgramRecommendState:NO];
    if ([config[kBUMPrivacyCanLocation] isEqual:@0]) [OSETManager shareInstance].isEnableLocation = NO;
    if ([config[kBUMPrivacyMotionInfo] isEqual:@"0"]) [OSETManager shareInstance].disableShake = YES;
}

- (nonnull NSMutableDictionary *)adnInitInfo {
    return [(self.initializationInfo ?: @{@"status": @NO, @"duration": @0}) mutableCopy];
}

- (void)didReceiveConfigUpdateRequest:(nonnull BUMUserConfig *)config {

}

@end
