//
//  OSETDemoSettingItem.m
//  OSETSDKDemo
//
//  设置页数据模型
//

#import "OSETDemoSettingItem.h"

@implementation OSETDemoSettingItem

// MARK: - init

+ (instancetype)infoItemWithTitle:(NSString *)title value:(NSString *(^)(void))valueBlock {
    OSETDemoSettingItem *item = [[self alloc] init];
    item.type = OSETDemoSettingItemTypeInfo;
    item.title = title;
    item.valueBlock = valueBlock;
    return item;
}

+ (instancetype)copyableItemWithTitle:(NSString *)title value:(NSString *(^)(void))valueBlock {
    OSETDemoSettingItem *item = [[self alloc] init];
    item.type = OSETDemoSettingItemTypeCopyableInfo;
    item.title = title;
    item.valueBlock = valueBlock;
    return item;
}

+ (instancetype)editableItemWithTitle:(NSString *)title
                                value:(NSString *(^)(void))valueBlock
                          placeholder:(NSString *)placeholder
                               commit:(void (^)(NSString *))commitBlock {
    OSETDemoSettingItem *item = [[self alloc] init];
    item.type = OSETDemoSettingItemTypeEditableText;
    item.title = title;
    item.valueBlock = valueBlock;
    item.editPlaceholder = placeholder;
    item.commitBlock = commitBlock;
    return item;
}

+ (instancetype)actionItemWithTitle:(NSString *)title action:(void (^)(void))actionBlock {
    return [self actionItemWithTitle:title destructive:YES action:actionBlock];
}

+ (instancetype)actionItemWithTitle:(NSString *)title
                        destructive:(BOOL)destructive
                             action:(void (^)(void))actionBlock {
    OSETDemoSettingItem *item = [[self alloc] init];
    item.type = OSETDemoSettingItemTypeAction;
    item.title = title;
    item.destructive = destructive;
    item.actionBlock = actionBlock;
    return item;
}

+ (instancetype)pickerItemWithTitle:(NSString *)title
                               value:(NSString *(^)(void))valueBlock
                             options:(NSArray<NSDictionary<NSString *, id> *> *)options
                              commit:(void (^)(NSString *value))commitBlock {
    OSETDemoSettingItem *item = [[self alloc] init];
    item.type = OSETDemoSettingItemTypePicker;
    item.title = title;
    item.valueBlock = valueBlock;
    item.pickerOptions = options;
    item.commitBlock = commitBlock;
    return item;
}

// MARK: - public

- (NSString *)displayValue {
    if (!self.valueBlock) {
        return @"";
    }
    return self.valueBlock() ?: @"";
}

@end

@implementation OSETDemoSettingSection

// MARK: - init

+ (instancetype)sectionWithTitle:(NSString *)title
                           items:(NSArray<OSETDemoSettingItem *> *)items
                          footer:(NSString *(^)(void))footerBlock {
    OSETDemoSettingSection *section = [[self alloc] init];
    section.title = title;
    section.items = items ?: @[];
    section.footerBlock = footerBlock;
    return section;
}

@end
