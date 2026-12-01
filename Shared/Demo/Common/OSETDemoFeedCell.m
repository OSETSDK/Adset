//
//  OSETDemoFeedCell.m
//  OSETSDKDemo
//
//  信息流 Demo 列表中的占位内容 Cell
//

#import "OSETDemoFeedCell.h"
#import "OSETDemoTheme.h"

static const CGFloat kOSETDemoFeedCellHeight = 32;

@interface OSETDemoFeedCell ()

@property (nonatomic, strong) UILabel *indexLabel;
@property (nonatomic, strong) UILabel *titleLabel;

@end

@implementation OSETDemoFeedCell

// MARK: - init

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.backgroundColor = [OSETDemoTheme pageBackgroundColor];
        [self setupUI];
    }
    return self;
}

// MARK: - public

+ (CGFloat)cellHeight {
    return kOSETDemoFeedCellHeight;
}

- (void)configureWithIndex:(NSInteger)index {
    self.indexLabel.text = [NSString stringWithFormat:@"%02ld", (long)index];
    self.titleLabel.text = @"列表占位内容";
}

// MARK: - private

- (void)setupUI {
    self.indexLabel = [[UILabel alloc] init];
    self.indexLabel.font = [UIFont monospacedDigitSystemFontOfSize:13 weight:UIFontWeightRegular];
    self.indexLabel.textColor = [OSETDemoTheme tertiaryTextColor];
    self.indexLabel.textAlignment = NSTextAlignmentRight;
    self.indexLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentView addSubview:self.indexLabel];

    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightRegular];
    self.titleLabel.textColor = [OSETDemoTheme primaryTextColor];
    self.titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentView addSubview:self.titleLabel];

    [NSLayoutConstraint activateConstraints:@[
        [self.indexLabel.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:16],
        [self.indexLabel.centerYAnchor constraintEqualToAnchor:self.contentView.centerYAnchor],
        [self.indexLabel.widthAnchor constraintEqualToConstant:24],

        [self.titleLabel.leadingAnchor constraintEqualToAnchor:self.indexLabel.trailingAnchor constant:12],
        [self.titleLabel.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-16],
        [self.titleLabel.centerYAnchor constraintEqualToAnchor:self.contentView.centerYAnchor]
    ]];
}

@end
