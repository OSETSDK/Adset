#import "AdExampleViewController.h"

@interface AdExampleViewController ()
@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) UITextField *slotField;
@property (nonatomic, strong) UIButton *loadButton;
@end

@implementation AdExampleViewController

+ (NSString *)formatName { return @"广告"; }
- (BOOL)needsUserID { return NO; }

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = [self.class formatName];
    self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    self.view.backgroundColor = UIColor.systemBackgroundColor;
    self.scrollView = [[UIScrollView alloc] init];
    self.scrollView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    self.scrollView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    self.scrollView.alwaysBounceVertical = YES;
    [self.view addSubview:self.scrollView];

    self.slotField = [self inputField:@"广告位 ID（Slot ID）"];
    self.slotField.text = self.defaultSlotID;
    if (self.needsUserID) _userIDField = [self inputField:@"业务用户 ID"];
    self.loadButton = [UIButton buttonWithConfiguration:UIButtonConfiguration.filledButtonConfiguration
                                          primaryAction:nil];
    [self.loadButton setTitle:@"加载并展示" forState:UIControlStateNormal];
    [self.loadButton addTarget:self action:@selector(load) forControlEvents:UIControlEventTouchUpInside];
    [self.scrollView addSubview:self.loadButton];

    _statusLabel = [[UILabel alloc] init];
    self.statusLabel.font = [UIFont systemFontOfSize:14];
    self.statusLabel.textColor = UIColor.secondaryLabelColor;
    self.statusLabel.numberOfLines = 2;
    [self.scrollView addSubview:self.statusLabel];
    _adContainer = [[UIView alloc] init];
    [self.scrollView addSubview:self.adContainer];
}

- (UITextField *)inputField:(NSString *)placeholder {
    UITextField *field = [[UITextField alloc] init];
    field.placeholder = placeholder;
    field.borderStyle = UITextBorderStyleRoundedRect;
    field.autocorrectionType = UITextAutocorrectionTypeNo;
    field.autocapitalizationType = UITextAutocapitalizationTypeNone;
    field.clearButtonMode = UITextFieldViewModeWhileEditing;
    [self.scrollView addSubview:field];
    return field;
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    self.scrollView.frame = self.view.safeAreaLayoutGuide.layoutFrame;
    CGFloat width = self.scrollView.bounds.size.width - 40;
    self.slotField.frame = CGRectMake(20, 20, width, 44);
    self.userIDField.frame = CGRectMake(20, 76, width, 44);
    CGFloat y = self.userIDField ? 132 : 76;
    self.loadButton.frame = CGRectMake(20, y, width, 46);
    self.statusLabel.frame = CGRectMake(20, y + 54, width, 42);
    UIView *adView = self.adContainer.subviews.firstObject;
    self.adContainer.frame = CGRectMake(20, y + 108, width, adView.bounds.size.height);
    if (adView) adView.center = CGPointMake(width / 2, adView.bounds.size.height / 2);
    self.scrollView.contentSize = CGSizeMake(self.scrollView.bounds.size.width, CGRectGetMaxY(self.adContainer.frame) + 20);
}

- (void)load {
    [self.view endEditing:YES];
    NSCharacterSet *spaces = NSCharacterSet.whitespaceAndNewlineCharacterSet;
    NSString *slotID = [self.slotField.text stringByTrimmingCharactersInSet:spaces];
    self.userIDField.text = [self.userIDField.text stringByTrimmingCharactersInSet:spaces];
    if (!slotID.length || (self.needsUserID && !self.userIDField.text.length)) {
        self.statusLabel.text = !slotID.length ? @"请输入广告位 ID" : @"请输入业务用户 ID";
        return;
    }
    self.slotField.enabled = NO;
    self.userIDField.enabled = NO;
    self.loadButton.enabled = NO;
    self.statusLabel.text = @"正在加载…";
    [self loadAdWithSlotID:slotID];
}

/** 各广告页面在这里创建并持有自己的广告实例。 */
- (void)loadAdWithSlotID:(NSString *)slotID {
}

- (void)finishWithMessage:(NSString *)message {
    self.slotField.enabled = YES;
    self.userIDField.enabled = YES;
    self.loadButton.enabled = YES;
    self.statusLabel.text = message;
}

/** Banner 和信息流使用实际返回的视图高度。 */
- (void)displayView:(UIView *)adView {
    if (adView.superview != self.adContainer) {
        [self removeAdView];
        [self.adContainer addSubview:adView];
    }
    [adView layoutIfNeeded];
    [self.view setNeedsLayout];
}

- (void)removeAdView {
    [self.adContainer.subviews.firstObject removeFromSuperview];
    [self.view setNeedsLayout];
}

@end
