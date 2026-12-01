//
//  DemoNativeViewCell.m
//  YhsADSProject
//
//  Created by Shens on 29/5/2025.
//

#import "DemoNativeViewCell.h"
#import <Adset/OSETSDK.h>

@implementation DemoNativeViewCell

- (instancetype)init
{
    self = [super init];
    if (self) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    return self;
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    return self;
}

- (void)dealloc {
}

- (void)prepareForReuse
{
    [super prepareForReuse];
}

- (void)adaptCustomSize {

}


+ (CGFloat)cellHeightWithUnifiedNativeAdDataObject:(OSETNativeDataAdObject *)dataObject
{
    return 300;
}
@end
