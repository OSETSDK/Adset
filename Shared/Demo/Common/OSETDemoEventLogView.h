//
//  OSETDemoEventLogView.h
//  OSETSDKDemo
//
//  广告回调日志面板
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, OSETDemoLogLevel) {
    OSETDemoLogLevelInfo,
    OSETDemoLogLevelSuccess,
    OSETDemoLogLevelFailure,
    OSETDemoLogLevelEvent
};

@interface OSETDemoEventLogView : UIView

/** 回调面板展开状态改变时通知控制器调整高度；copy持有，调用方使用弱引用。 */
@property (nonatomic, copy, nullable) void (^expandedDidChange)(BOOL expanded);

- (void)appendLog:(NSString *)text level:(OSETDemoLogLevel)level;

- (void)clearLogs;

@end

NS_ASSUME_NONNULL_END
