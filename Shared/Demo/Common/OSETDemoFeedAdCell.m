//
//  OSETDemoFeedAdCell.m
//  OSETSDKDemo
//
//  信息流 Demo 列表中承载广告 View 的 Cell
//

#import "OSETDemoFeedAdCell.h"
#import "OSETDemoTheme.h"

static const CGFloat kOSETDemoFeedAdCellCorner = 10;

// MARK: - OSETDemoDashedBorderView

@interface OSETDemoDashedBorderView : UIView

@end

@implementation OSETDemoDashedBorderView

+ (Class)layerClass {
    return [CAShapeLayer class];
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [OSETDemoTheme cardBackgroundColor];
        self.layer.cornerRadius = kOSETDemoFeedAdCellCorner;
        CAShapeLayer *shapeLayer = (CAShapeLayer *)self.layer;
        shapeLayer.fillColor = [UIColor clearColor].CGColor;
        shapeLayer.lineWidth = 1;
        shapeLayer.lineDashPattern = @[@5, @4];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CAShapeLayer *shapeLayer = (CAShapeLayer *)self.layer;
    shapeLayer.strokeColor = [[UIColor systemBlueColor] colorWithAlphaComponent:0.5].CGColor;
    shapeLayer.path = [UIBezierPath bezierPathWithRoundedRect:CGRectInset(self.bounds, 0.5, 0.5)
                                                cornerRadius:kOSETDemoFeedAdCellCorner].CGPath;
}

@end

// MARK: - OSETDemoFeedAdCell

@interface OSETDemoFeedAdCell ()

@property (nonatomic, strong) OSETDemoDashedBorderView *placeholderView;
@property (nonatomic, strong) UILabel *placeholderTitleLabel;
@property (nonatomic, strong) UILabel *placeholderDetailLabel;
@property (nonatomic, strong) UILabel *badgeLabel;
@property (nonatomic, weak) UIView *adView;

@end

@implementation OSETDemoFeedAdCell

// MARK: - init

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.backgroundColor = [OSETDemoTheme pageBackgroundColor];
        self.separatorInset = UIEdgeInsetsMake(0, 0, 0, CGFLOAT_MAX);
        [self setupUI];
    }
    return self;
}

// MARK: - life cycle

- (void)layoutSubviews {
    [super layoutSubviews];
    if (self.adView.superview == self.contentView) {
        CGSize size = self.adView.bounds.size;
        CGFloat width = size.width > 0 ? MIN(size.width, self.contentView.bounds.size.width) : self.contentView.bounds.size.width;
        CGFloat height = size.height > 0 ? size.height : self.contentView.bounds.size.height;
        self.adView.frame = CGRectMake((self.contentView.bounds.size.width - width) / 2.0,
                                       (self.contentView.bounds.size.height - height) / 2.0,
                                       width,
                                       height);
    }
}

// MARK: - public

- (void)configureWithAdView:(UIView *)adView index:(NSInteger)index {
    self.badgeLabel.text = [NSString stringWithFormat:@"广告位 · 第 %ld 条", (long)index];
    if (self.adView != adView) {
        [self.adView removeFromSuperview];
        self.adView = adView;
    }
    if (adView) {
        self.placeholderView.hidden = YES;
        self.badgeLabel.hidden = YES;
        if (adView.superview != self.contentView) {
            [self.contentView addSubview:adView];
        }
    } else {
        self.placeholderView.hidden = NO;
        self.badgeLabel.hidden = NO;
    }
    [self setNeedsLayout];
}

// MARK: - private

- (void)setupUI {
    self.placeholderView = [[OSETDemoDashedBorderView alloc] init];
    self.placeholderView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentView addSubview:self.placeholderView];

    self.placeholderTitleLabel = [[UILabel alloc] init];
    self.placeholderTitleLabel.text = @"广告位";
    self.placeholderTitleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    self.placeholderTitleLabel.textColor = [UIColor systemBlueColor];
    self.placeholderTitleLabel.textAlignment = NSTextAlignmentCenter;
    self.placeholderTitleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.placeholderView addSubview:self.placeholderTitleLabel];

    self.placeholderDetailLabel = [[UILabel alloc] init];
    self.placeholderDetailLabel.text = @"点击上方「请求广告」加载";
    self.placeholderDetailLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightRegular];
    self.placeholderDetailLabel.textColor = [OSETDemoTheme secondaryTextColor];
    self.placeholderDetailLabel.textAlignment = NSTextAlignmentCenter;
    self.placeholderDetailLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.placeholderView addSubview:self.placeholderDetailLabel];

    self.badgeLabel = [[UILabel alloc] init];
    self.badgeLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightMedium];
    self.badgeLabel.textColor = [OSETDemoTheme tertiaryTextColor];
    self.badgeLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentView addSubview:self.badgeLabel];

    [NSLayoutConstraint activateConstraints:@[
        [self.placeholderView.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:16],
        [self.placeholderView.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-16],
        [self.placeholderView.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:6],
        [self.placeholderView.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-6],

        [self.placeholderTitleLabel.centerXAnchor constraintEqualToAnchor:self.placeholderView.centerXAnchor],
        [self.placeholderTitleLabel.centerYAnchor constraintEqualToAnchor:self.placeholderView.centerYAnchor constant:-9],
        [self.placeholderDetailLabel.centerXAnchor constraintEqualToAnchor:self.placeholderView.centerXAnchor],
        [self.placeholderDetailLabel.topAnchor constraintEqualToAnchor:self.placeholderTitleLabel.bottomAnchor constant:3],

        [self.badgeLabel.leadingAnchor constraintEqualToAnchor:self.placeholderView.leadingAnchor constant:10],
        [self.badgeLabel.topAnchor constraintEqualToAnchor:self.placeholderView.topAnchor constant:7]
    ]];
}

@end
