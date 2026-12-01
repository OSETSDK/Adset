//
//  OSETDemoFeedAdCell.h
//  OSETSDKDemo
//
//  信息流 Demo 列表中承载广告 View 的 Cell
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface OSETDemoFeedAdCell : UITableViewCell

- (void)configureWithAdView:(nullable UIView *)adView index:(NSInteger)index;

@end

NS_ASSUME_NONNULL_END
