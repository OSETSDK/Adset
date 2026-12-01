//
//  OSETDemoSettingItem.h
//  OSETSDKDemo
//
//  设置页数据模型
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, OSETDemoSettingItemType) {
    OSETDemoSettingItemTypeInfo,
    OSETDemoSettingItemTypeCopyableInfo,
    OSETDemoSettingItemTypeEditableText,
    OSETDemoSettingItemTypeAction,
    OSETDemoSettingItemTypePicker
};

@interface OSETDemoSettingItem : NSObject

@property (nonatomic, assign) OSETDemoSettingItemType type;
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy, nullable) NSString *editPlaceholder;
@property (nonatomic, copy, nullable) NSString *editHint;
@property (nonatomic, copy, nullable) NSString *(^valueBlock)(void);
@property (nonatomic, copy, nullable) void (^commitBlock)(NSString *value);
@property (nonatomic, copy, nullable) void (^actionBlock)(void);
/// 仅对 Action 生效:YES 红字居中(清空类),NO 蓝字左对齐(执行类)。
/// 属性本身默认 NO;走 +actionItemWithTitle:action: 这个便捷构造器时才置 YES。
@property (nonatomic, assign) BOOL destructive;
// 每个 option: @{@"title": 展示文案, @"value": 选中后传给 commitBlock 的值, @"enabled": @(BOOL)}
@property (nonatomic, copy, nullable) NSArray<NSDictionary<NSString *, id> *> *pickerOptions;

+ (instancetype)infoItemWithTitle:(NSString *)title value:(NSString *(^)(void))valueBlock;

+ (instancetype)copyableItemWithTitle:(NSString *)title value:(NSString *(^)(void))valueBlock;

+ (instancetype)editableItemWithTitle:(NSString *)title
                                value:(NSString *(^)(void))valueBlock
                          placeholder:(nullable NSString *)placeholder
                               commit:(void (^)(NSString *value))commitBlock;

/// destructive = YES 的便捷版本。
+ (instancetype)actionItemWithTitle:(NSString *)title action:(void (^)(void))actionBlock;

+ (instancetype)actionItemWithTitle:(NSString *)title
                        destructive:(BOOL)destructive
                             action:(void (^)(void))actionBlock;

+ (instancetype)pickerItemWithTitle:(NSString *)title
                               value:(NSString *(^)(void))valueBlock
                             options:(NSArray<NSDictionary<NSString *, id> *> *)options
                              commit:(void (^)(NSString *value))commitBlock;

- (NSString *)displayValue;

@end

@interface OSETDemoSettingSection : NSObject

@property (nonatomic, copy, nullable) NSString *title;
@property (nonatomic, copy, nullable) NSString *(^footerBlock)(void);
@property (nonatomic, copy) NSArray<OSETDemoSettingItem *> *items;

+ (instancetype)sectionWithTitle:(nullable NSString *)title
                           items:(NSArray<OSETDemoSettingItem *> *)items
                          footer:(nullable NSString *(^)(void))footerBlock;

@end

NS_ASSUME_NONNULL_END
