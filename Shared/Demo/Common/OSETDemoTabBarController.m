//
//  OSETDemoTabBarController.m
//  OSETSDKDemo
//
//  Demo 主容器：广告列表 + 设置
//

#import "OSETDemoTabBarController.h"
#import "OSETDemoConfig.h"
#import "OSETDemoSettingsViewController.h"
#import "OSETDemoTheme.h"
#import "ViewController.h"

@implementation OSETDemoTabBarController

// MARK: - life cycle

- (void)viewDidLoad {
    [super viewDidLoad];
    self.viewControllers = @[
        [self wrap:[[ViewController alloc] init]
             title:[OSETDemoConfig demoDisplayName]
            symbol:@"list.bullet.rectangle"
        identifier:@"demo.tab.home"],
        [self wrap:[[OSETDemoSettingsViewController alloc] init]
             title:@"Settings"
            symbol:@"gearshape"
        identifier:@"demo.tab.settings"]
    ];
}

// MARK: - private

- (UINavigationController *)wrap:(UIViewController *)viewController
                           title:(NSString *)title
                          symbol:(NSString *)symbol
                      identifier:(NSString *)identifier {
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:viewController];
    nav.tabBarItem = [[UITabBarItem alloc] initWithTitle:title
                                                  image:[OSETDemoTheme symbolImageNamed:symbol]
                                                    tag:0];
    nav.tabBarItem.accessibilityIdentifier = identifier;
    return nav;
}

@end
