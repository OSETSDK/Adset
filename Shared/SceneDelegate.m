#import "SceneDelegate.h"
#import "AppDelegate.h"
#import "OSETDemoConfig.h"
#import "OSETDemoTabBarController.h"
#import <AppTrackingTransparency/AppTrackingTransparency.h>

@interface SceneDelegate ()
/** 当前场景是否已经提示选择媒体账户。 */
@property (nonatomic, assign) BOOL accountPromptShown;
@end

@implementation SceneDelegate

- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session
      options:(UISceneConnectionOptions *)connectionOptions {
    if (![scene isKindOfClass:UIWindowScene.class]) return;
    UIWindow *window = [[UIWindow alloc] initWithWindowScene:(UIWindowScene *)scene];
    window.rootViewController = [[OSETDemoTabBarController alloc] init];
    self.window = window;
    /** 保留现有 Demo 回调访问主窗口的入口，窗口生命周期由场景代理管理。 */
    ((AppDelegate *)UIApplication.sharedApplication.delegate).window = window;
    [window makeKeyAndVisible];
    [self scene:scene openURLContexts:connectionOptions.URLContexts];
}

- (void)sceneDidBecomeActive:(UIScene *)scene {
    if (@available(iOS 14.0, *)) {
        if (ATTrackingManager.trackingAuthorizationStatus == ATTrackingManagerAuthorizationStatusNotDetermined) {
            [ATTrackingManager requestTrackingAuthorizationWithCompletionHandler:^(__unused ATTrackingManagerAuthorizationStatus status) {}];
        }
    }
    if (!self.accountPromptShown && [OSETDemoConfig sharedConfig].appId.length == 0) {
        self.accountPromptShown = YES;
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"警告"
            message:@"尚未选择媒体账户\n请到「设置」页选择媒体账户后重启 App"
            preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:nil]];
        [self.window.rootViewController presentViewController:alert animated:YES completion:nil];
    }
}

- (void)scene:(UIScene *)scene openURLContexts:(NSSet<UIOpenURLContext *> *)URLContexts {
    AppDelegate *delegate = (AppDelegate *)UIApplication.sharedApplication.delegate;
    for (UIOpenURLContext *context in URLContexts) {
        NSMutableDictionary *options = [NSMutableDictionary dictionary];
        if (context.options.sourceApplication) options[UIApplicationOpenURLOptionsSourceApplicationKey] = context.options.sourceApplication;
        if (context.options.annotation) options[UIApplicationOpenURLOptionsAnnotationKey] = context.options.annotation;
        options[UIApplicationOpenURLOptionsOpenInPlaceKey] = @(context.options.openInPlace);
        [delegate application:UIApplication.sharedApplication openURL:context.URL options:options];
    }
}

- (void)sceneDidDisconnect:(UIScene *)scene {
    AppDelegate *delegate = (AppDelegate *)UIApplication.sharedApplication.delegate;
    if (delegate.window == self.window) delegate.window = nil;
    self.window = nil;
}

@end
