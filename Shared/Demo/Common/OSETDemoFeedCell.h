//
//  OSETDemoFeedCell.h
//  OSETSDKDemo
//
//  信息流 Demo 列表中的占位内容 Cell
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface OSETDemoFeedCell : UITableViewCell

+ (CGFloat)cellHeight;

- (void)configureWithIndex:(NSInteger)index;

@end

NS_ASSUME_NONNULL_END
