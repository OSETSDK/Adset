//
//  AppDelegate.m
//  OSETSDKDemo
//
//  Created by wuqihan on 2026/5/19.
//

#import "AppDelegate.h"
#import <Adset/OSETSDK.h>
#import "OSETDemoConfig.h"
#import "OSETDemoSlotPresets.h"

@interface AppDelegate ()<OSETSplashAdDelegate,OSETBannerAdDelegate>

@property (nonatomic,strong) OSETSplashAd *splashAd;
@property (nonatomic,strong) NSMutableArray * arr;
@property (nonatomic, strong, nullable) OSETBannerAd *bannerAd;


@end

@implementation AppDelegate
@synthesize window = _window;

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    OSETDemoConfig *config = [OSETDemoConfig sharedConfig];
    [config applyPrivacySwitchesToSDK];
    NSString *appId = config.appId;
    if (appId.length == 0) {
        // 首次安装未选媒体账户：configure: 对空 AppID 直接 return，这里跳过整个 SDK 初始化 + 开屏，
        // 引导用户去设置页选账户后重启。
        NSLog(@"[OSET_DemoLog] 未选择媒体账户，SDK 未初始化，请到「设置」页选择后重启");
        return YES;
    }
    NSLog(@"oset-Demo 本次生效 AppID = %@", appId);
    [OSETManager configure:appId];
    [config freezeLaunchAppId];

    return YES;
}


-(void)bannerDidReceiveSuccess:(id)bannerView slotId:(NSString *)slotId{
    [self.window addSubview:bannerView];
}

#pragma mark OSETSplashAdDelegate
- (void)splashDidReceiveSuccess:(nonnull id)splashAd slotId:(nonnull NSString *)slotId {
    NSLog(@"osetsplashDidReceiveSuccess加载成功,%ld",(long)self.splashAd.eCPM);
    NSLog(@"oset-用户结束请求广告成功\n--------------------------\n");
    [self.splashAd showSplashAd];
}
- (void)splashLoadToFailed:(nonnull id)splashAd error:(nonnull NSError *)error {
    NSLog(@"oset加载失败%@",error);
    NSLog(@"oset-用户结束请求广告失败");
}

- (void)splashAdExposured:(id)splashAd{
    NSLog(@"oset splashAdExposured");

}

- (void)splashDidClick:(nonnull id)splashAd {
    NSLog(@"oset开屏点击");
}
/// 开屏将要关闭
- (void)splashWillClose:(id)splashAd{
    NSLog(@"oset开屏将要关闭");
}
- (void)splashDidClose:(nonnull id)splashAd {
    NSLog(@"oset开屏关闭");
}
//- (BOOL)application:(UIApplication *)application
//            openURL:(NSURL *)url
//  sourceApplication:(NSString *)sourceApplication
//         annotation:(id)annotation {
//    if ([url.host isEqualToString:@"safepay"]) {
//        //跳转支付宝钱包进行支付，处理支付结果
////        [[AlipaySDK defaultService] processOrderWithPaymentResult:url standbyCallback:nil];
//    }
//    return YES;
//}
// NOTE: 9.0以后使用新API接口
- (BOOL)application:(UIApplication *)app openURL:(NSURL *)url options:(NSDictionary<NSString*, id> *)options
{
    if ([url.host isEqualToString:@"safepay"]) {
        //跳转支付宝钱包进行支付，处理支付结果
//        [[AlipaySDK defaultService] processOrderWithPaymentResult:url standbyCallback:nil];
    }
    return YES;
}

@end
