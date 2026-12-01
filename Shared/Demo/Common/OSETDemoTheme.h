//
//  OSETDemoTheme.h
//  OSETSDKDemo
//
//  Demo 外观适配（工程最低支持 iOS 12，统一在此处兜底 iOS 13 新 API）
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface OSETDemoTheme : NSObject

+ (UIColor *)primaryTextColor;

+ (UIColor *)secondaryTextColor;

+ (UIColor *)tertiaryTextColor;

+ (UIColor *)pageBackgroundColor;

+ (UIColor *)adsetPageBackgroundColor;

+ (UIColor *)cardBackgroundColor;

+ (UITableViewStyle)groupedTableViewStyle;

+ (nullable UIImage *)symbolImageNamed:(NSString *)name;

@end

NS_ASSUME_NONNULL_END
