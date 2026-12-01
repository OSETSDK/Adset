//
//  OSETDemoEventLogView.m
//  OSETSDKDemo
//
//  广告回调日志面板
//

#import "OSETDemoEventLogView.h"
#import "OSETDemoTheme.h"

static const NSInteger kOSETDemoLogMaxCount = 300;

@interface OSETDemoEventLogView ()

@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UIButton *clearButton;
/** 展开按钮由面板持有；收起只隐藏正文，不清除已记录回调。 */
@property (nonatomic, strong) UIButton *toggleButton;
@property (nonatomic, assign) BOOL expanded;
@property (nonatomic, strong) UITextView *textView;
@property (nonatomic, strong) UILabel *placeholderLabel;
@property (nonatomic, strong) NSMutableArray<NSAttributedString *> *lines;
@property (nonatomic, strong) NSDateFormatter *timeFormatter;

@end

@implementation OSETDemoEventLogView

// MARK: - init

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _lines = [NSMutableArray array];
        _timeFormatter = [[NSDateFormatter alloc] init];
        _timeFormatter.dateFormat = @"HH:mm:ss.SSS";
        [self setupUI];
    }
    return self;
}

// MARK: - public

- (void)appendLog:(NSString *)text level:(OSETDemoLogLevel)level {
    if (text.length == 0) {
        return;
    }
    if (![NSThread isMainThread]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self appendLog:text level:level];
        });
        return;
    }

    NSString *line = [NSString stringWithFormat:@"%@  %@%@\n",
                      [self.timeFormatter stringFromDate:[NSDate date]],
                      [self prefixForLevel:level],
                      text];
    NSDictionary *attributes = @{
        NSFontAttributeName: [UIFont monospacedDigitSystemFontOfSize:12 weight:UIFontWeightRegular],
        NSForegroundColorAttributeName: [self colorForLevel:level]
    };
    [self.lines addObject:[[NSAttributedString alloc] initWithString:line attributes:attributes]];
    if (self.lines.count > kOSETDemoLogMaxCount) {
        [self.lines removeObjectsInRange:NSMakeRange(0, self.lines.count - kOSETDemoLogMaxCount)];
    }
    [self reloadText];
}

- (void)clearLogs {
    [self.lines removeAllObjects];
    [self reloadText];
}

// MARK: - private

- (void)setupUI {
    self.backgroundColor = [OSETDemoTheme cardBackgroundColor];
    self.layer.cornerRadius = 12;
    self.layer.masksToBounds = YES;

    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.text = @"广告回调";
    self.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    self.titleLabel.textColor = [OSETDemoTheme secondaryTextColor];
    self.titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:self.titleLabel];

    self.toggleButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.toggleButton setTitle:@"展开" forState:UIControlStateNormal];
    self.toggleButton.accessibilityLabel = @"展开回调";
    self.toggleButton.accessibilityIdentifier = @"demo.ad.log.toggle";
    self.toggleButton.titleLabel.font = [UIFont systemFontOfSize:13];
    [self.toggleButton addTarget:self action:@selector(toggleExpanded) forControlEvents:UIControlEventTouchUpInside];
    self.toggleButton.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:self.toggleButton];

    self.clearButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.clearButton setTitle:@"清空" forState:UIControlStateNormal];
    self.clearButton.accessibilityIdentifier = @"demo.ad.log.clear";
    self.clearButton.titleLabel.font = [UIFont systemFontOfSize:13];
    [self.clearButton addTarget:self action:@selector(clearLogs) forControlEvents:UIControlEventTouchUpInside];
    self.clearButton.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:self.clearButton];

    self.textView = [[UITextView alloc] init];
    self.textView.accessibilityIdentifier = @"demo.ad.log.text";
    self.textView.backgroundColor = [UIColor clearColor];
    self.textView.editable = NO;
    self.textView.hidden = YES;
    self.textView.textContainerInset = UIEdgeInsetsMake(0, 8, 8, 8);
    self.textView.alwaysBounceVertical = YES;
    self.textView.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:self.textView];

    self.placeholderLabel = [[UILabel alloc] init];
    self.placeholderLabel.hidden = YES;
    self.placeholderLabel.text = @"暂无回调，点击「请求广告」开始";
    self.placeholderLabel.font = [UIFont systemFontOfSize:12];
    self.placeholderLabel.textColor = [OSETDemoTheme tertiaryTextColor];
    self.placeholderLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:self.placeholderLabel];

    [NSLayoutConstraint activateConstraints:@[
        [self.titleLabel.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:12],
        [self.titleLabel.topAnchor constraintEqualToAnchor:self.topAnchor constant:8],

        [self.clearButton.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-12],
        [self.clearButton.centerYAnchor constraintEqualToAnchor:self.titleLabel.centerYAnchor],
        [self.toggleButton.trailingAnchor constraintEqualToAnchor:self.clearButton.leadingAnchor constant:-16],
        [self.toggleButton.centerYAnchor constraintEqualToAnchor:self.titleLabel.centerYAnchor],
        [self.toggleButton.heightAnchor constraintEqualToConstant:30],
        [self.titleLabel.trailingAnchor constraintLessThanOrEqualToAnchor:self.toggleButton.leadingAnchor constant:-8],

        [self.textView.topAnchor constraintEqualToAnchor:self.titleLabel.bottomAnchor constant:4],
        [self.textView.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:4],
        [self.textView.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-4],
        [self.textView.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],

        [self.placeholderLabel.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
        [self.placeholderLabel.centerYAnchor constraintEqualToAnchor:self.textView.centerYAnchor]
    ]];
}

/** 保留所有回调，仅切换正文可见性；面板高度由宿主控制器统一调整。 */
- (void)toggleExpanded {
    self.expanded = !self.expanded;
    [self.toggleButton setTitle:self.expanded ? @"收起" : @"展开" forState:UIControlStateNormal];
    self.toggleButton.accessibilityLabel = self.expanded ? @"收起回调" : @"展开回调";
    [self reloadText];
    if (self.expandedDidChange) self.expandedDidChange(self.expanded);
}

- (void)reloadText {
    NSMutableAttributedString *content = [[NSMutableAttributedString alloc] init];
    for (NSAttributedString *line in self.lines) {
        [content appendAttributedString:line];
    }
    self.textView.attributedText = content;
    self.titleLabel.text = [NSString stringWithFormat:@"广告回调 (%lu)", (unsigned long)self.lines.count];
    self.textView.hidden = !self.expanded;
    self.placeholderLabel.hidden = !self.expanded || self.lines.count > 0;
    if (content.length > 0) {
        [self.textView scrollRangeToVisible:NSMakeRange(content.length - 1, 1)];
    }
}

- (NSString *)prefixForLevel:(OSETDemoLogLevel)level {
    switch (level) {
        case OSETDemoLogLevelSuccess:
            return @"✅ ";
        case OSETDemoLogLevelFailure:
            return @"❌ ";
        case OSETDemoLogLevelEvent:
            return @"◆ ";
        case OSETDemoLogLevelInfo:
        default:
            return @"· ";
    }
}

- (UIColor *)colorForLevel:(OSETDemoLogLevel)level {
    switch (level) {
        case OSETDemoLogLevelSuccess:
            return [UIColor systemGreenColor];
        case OSETDemoLogLevelFailure:
            return [UIColor systemRedColor];
        case OSETDemoLogLevelEvent:
            return [UIColor systemBlueColor];
        case OSETDemoLogLevelInfo:
        default:
            return [OSETDemoTheme secondaryTextColor];
    }
}

@end
