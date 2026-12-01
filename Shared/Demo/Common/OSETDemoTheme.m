//
//  OSETDemoTheme.m
//  OSETSDKDemo
//
//  Demo 外观适配（工程最低支持 iOS 12，统一在此处兜底 iOS 13 新 API）
//

#import "OSETDemoTheme.h"

@implementation OSETDemoTheme

// MARK: - public

+ (UIColor *)primaryTextColor {
    if (@available(iOS 13.0, *)) {
        return [UIColor labelColor];
    }
    return [UIColor blackColor];
}

+ (UIColor *)secondaryTextColor {
    if (@available(iOS 13.0, *)) {
        return [UIColor secondaryLabelColor];
    }
    return [UIColor grayColor];
}

+ (UIColor *)tertiaryTextColor {
    if (@available(iOS 13.0, *)) {
        return [UIColor tertiaryLabelColor];
    }
    return [UIColor lightGrayColor];
}

/** 新SDK Demo统一使用绿色页面背景，方便与老Demo并排比对；深色模式使用对应深绿色。 */
+ (UIColor *)pageBackgroundColor {
    return [self adsetPageBackgroundColor];
}

+ (UIColor *)adsetPageBackgroundColor {
    if (@available(iOS 13.0, *)) {
        return [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *trait) {
            if (trait.userInterfaceStyle == UIUserInterfaceStyleDark) {
                return [UIColor colorWithRed:0.12 green:0.22 blue:0.16 alpha:1.0];
            }
            return [UIColor colorWithRed:0.85 green:0.95 blue:0.86 alpha:1.0];
        }];
    }
    return [UIColor colorWithRed:0.85 green:0.95 blue:0.86 alpha:1.0];
}

+ (UIColor *)cardBackgroundColor {
    if (@available(iOS 13.0, *)) {
        return [UIColor secondarySystemBackgroundColor];
    }
    return [UIColor colorWithWhite:0.94 alpha:1.0];
}

+ (UITableViewStyle)groupedTableViewStyle {
    if (@available(iOS 13.0, *)) {
        return UITableViewStyleInsetGrouped;
    }
    return UITableViewStyleGrouped;
}

+ (UIImage *)symbolImageNamed:(NSString *)name {
    if (name.length == 0) {
        return nil;
    }
    if (@available(iOS 13.0, *)) {
        return [UIImage systemImageNamed:name];
    }
    return nil;
}

@end
