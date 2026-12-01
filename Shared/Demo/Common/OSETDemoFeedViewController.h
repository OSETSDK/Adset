//
//  OSETDemoFeedViewController.h
//  OSETSDKDemo
//
//  信息流类广告 Demo 基类：内置占位列表 + 可调整的广告插入位置
//

#import "BaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface OSETDemoFeedViewController : BaseViewController

/// 广告在列表中的位置，从 1 开始，默认 3
@property (nonatomic, assign) NSInteger adIndex;

/// 列表总行数（含广告行），默认 20
@property (nonatomic, assign) NSInteger feedRowCount;

/// 广告未加载时占位行高度，默认 120
@property (nonatomic, assign) CGFloat adPlaceholderHeight;

/// 赋值后自动刷新列表，置 nil 回到占位状态
@property (nonatomic, strong, nullable) UIView *adView;

@property (nonatomic, strong, readonly) UITableView *tableView;

- (void)reloadFeed;

@end

NS_ASSUME_NONNULL_END
