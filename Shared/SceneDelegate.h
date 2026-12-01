#import <UIKit/UIKit.h>

/** 两种交付 Demo 共用的场景入口，管理窗口、跟踪授权及场景 URL 回调。 */
@interface SceneDelegate : UIResponder <UIWindowSceneDelegate>

/** 当前场景的主窗口，由场景代理强持有，在场景断开时释放。 */
@property (nonatomic, strong, nullable) UIWindow *window;

@end
