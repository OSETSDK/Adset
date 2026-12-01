//
//  BaseViewController.m
//  YhsADSProject
//
//  Created by 熊俊 on 2019/11/8.
//  Copyright © 2019 熊俊. All rights reserved.
//

#import "BaseViewController.h"
#import "OSETDemoConfig.h"
#import "OSETDemoTheme.h"

@interface BaseViewController ()<UITextFieldDelegate>

@property (nonatomic, strong) UITextField *textField;
@property (nonatomic, strong) UIButton *showBtn;
@property (nonatomic, strong) UIButton *playBtn;
@property (nonatomic, strong) UIView *contentView;
@property (nonatomic, strong) UIStackView *actionStack;
@property (nonatomic, strong) OSETDemoEventLogView *logView;
/** 回调区域高度，单位pt；收起40、展开140，由控制器持有约束。 */
@property (nonatomic, strong) NSLayoutConstraint *logHeightConstraint;
@end

@implementation BaseViewController

@synthesize slotId = _slotId;

// MARK: - life cycle

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [OSETDemoTheme pageBackgroundColor];
    [self setupUI];
    [self setupNavigationRightItems];
    self.textField.text = [self storedSlotId];
}

// MARK: - public

- (void)showAd {
    OSETBaseAd *ad = [self makeAdInstance];
    if (ad) [self normalLoadAd:ad];
}

- (OSETBaseAd *)makeAdInstance {
    return nil;
}

- (void)normalLoadAd:(OSETBaseAd *)ad {
}

- (void)playAd {
}

- (NSArray<UIBarButtonItem *> *)additionalRightBarButtonItems {
    return @[];
}

- (UIView *)additionalRequestActionView {
    return nil;
}

- (void)logInfo:(NSString *)format, ... {
    va_list args;
    va_start(args, format);
    [self appendLogWithFormat:format arguments:args level:OSETDemoLogLevelInfo];
    va_end(args);
}

- (void)logSuccess:(NSString *)format, ... {
    va_list args;
    va_start(args, format);
    [self appendLogWithFormat:format arguments:args level:OSETDemoLogLevelSuccess];
    va_end(args);
}

- (void)logFailure:(NSString *)format, ... {
    va_list args;
    va_start(args, format);
    [self appendLogWithFormat:format arguments:args level:OSETDemoLogLevelFailure];
    va_end(args);
}

- (void)logEvent:(NSString *)format, ... {
    va_list args;
    va_start(args, format);
    [self appendLogWithFormat:format arguments:args level:OSETDemoLogLevelEvent];
    va_end(args);
}

// MARK: - accessor

- (NSString *)slotId {
    NSString *typed = [self trim:self.textField.text];
    if (typed.length > 0) {
        return typed;
    }
    return [self storedSlotId];
}

- (void)setSlotId:(NSString *)slotId {
    _slotId = [slotId copy];
    if (self.isViewLoaded) {
        self.textField.text = _slotId;
    }
}

- (void)setRequestActionTitle:(NSString *)requestActionTitle {
    _requestActionTitle = [requestActionTitle copy];
    if (requestActionTitle.length > 0 && self.isViewLoaded) {
        [self.showBtn setTitle:requestActionTitle forState:UIControlStateNormal];
    }
}

- (void)setSupportsPlayAction:(BOOL)supportsPlayAction {
    _supportsPlayAction = supportsPlayAction;
    if (self.isViewLoaded) {
        self.playBtn.hidden = !supportsPlayAction;
    }
}

- (void)setPlayActionTitle:(NSString *)playActionTitle {
    _playActionTitle = [playActionTitle copy];
    if (playActionTitle.length > 0 && self.isViewLoaded) {
        [self.playBtn setTitle:playActionTitle forState:UIControlStateNormal];
    }
}

// MARK: - private

- (void)setupUI {
    UIView *card = [[UIView alloc] init];
    card.backgroundColor = [OSETDemoTheme cardBackgroundColor];
    card.layer.cornerRadius = 12;
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:card];

    UILabel *slotLabel = [[UILabel alloc] init];
    slotLabel.text = @"广告位 ID";
    slotLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    slotLabel.textColor = [OSETDemoTheme secondaryTextColor];
    slotLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:slotLabel];

    self.textField.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:self.textField];

    self.actionStack = [[UIStackView alloc] initWithArrangedSubviews:@[self.showBtn, self.playBtn]];
    self.actionStack.axis = UILayoutConstraintAxisHorizontal;
    self.actionStack.distribution = UIStackViewDistributionFillEqually;
    self.actionStack.spacing = 12;
    self.playBtn.hidden = !self.supportsPlayAction;
    UIView *additionalView = [self additionalRequestActionView];
    if (additionalView) {
        [self.actionStack addArrangedSubview:additionalView];
    }

    UIStackView *buttonsStack = [[UIStackView alloc] initWithArrangedSubviews:@[self.actionStack]];
    buttonsStack.axis = UILayoutConstraintAxisVertical;
    buttonsStack.spacing = 6;
    buttonsStack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:buttonsStack];

    self.contentView = [[UIView alloc] init];
    self.contentView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:self.contentView];

    self.logView = [[OSETDemoEventLogView alloc] init];
    self.logView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:self.logView];

    UILayoutGuide *guide = nil;
    if (@available(iOS 11.0, *)) {
        guide = self.view.safeAreaLayoutGuide;
    }
    NSLayoutYAxisAnchor *topAnchor = guide ? guide.topAnchor : self.view.topAnchor;
    NSLayoutYAxisAnchor *bottomAnchor = guide ? guide.bottomAnchor : self.view.bottomAnchor;
    self.logHeightConstraint = [self.logView.heightAnchor constraintEqualToConstant:40];
    __weak typeof(self) weakSelf = self;
    self.logView.expandedDidChange = ^(BOOL expanded) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;
        strongSelf.logHeightConstraint.constant = expanded ? 140 : 40;
        [UIView animateWithDuration:0.2 animations:^{ [strongSelf.view layoutIfNeeded]; }];
    };

    [NSLayoutConstraint activateConstraints:@[
        [card.topAnchor constraintEqualToAnchor:topAnchor constant:6],
        [card.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:16],
        [card.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-16],

        [slotLabel.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:6],
        [slotLabel.topAnchor constraintEqualToAnchor:card.topAnchor constant:6],

        [self.textField.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:6],
        [self.textField.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-6],
        [self.textField.topAnchor constraintEqualToAnchor:slotLabel.bottomAnchor constant:2],
        [self.textField.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-4],
        [self.textField.heightAnchor constraintEqualToConstant:30],

        [buttonsStack.topAnchor constraintEqualToAnchor:card.bottomAnchor constant:6],
        [buttonsStack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor],
        [buttonsStack.trailingAnchor constraintEqualToAnchor:card.trailingAnchor],
        [self.actionStack.heightAnchor constraintEqualToConstant:36],

        [self.contentView.topAnchor constraintEqualToAnchor:buttonsStack.bottomAnchor constant:6],
        [self.contentView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.contentView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],

        [self.logView.topAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:6],
        [self.logView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:16],
        [self.logView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-16],
        [self.logView.bottomAnchor constraintEqualToAnchor:bottomAnchor constant:-6],
        self.logHeightConstraint
    ]];
}

- (void)setupNavigationRightItems {
    NSMutableArray<UIBarButtonItem *> *items = [NSMutableArray array];
    OSETDemoMediaAccount *account = [[OSETDemoConfig sharedConfig] runningAccount];
    if ([account presetsForAdType:self.adType].count > 0) {
        [items addObject:[[UIBarButtonItem alloc] initWithTitle:@"预设"
                                                         style:UIBarButtonItemStylePlain
                                                        target:self
                                                        action:@selector(onPresetItem:)]];
    }
    [items addObjectsFromArray:[self additionalRightBarButtonItems]];
    self.navigationItem.rightBarButtonItems = items.count > 0 ? items : nil;
}

- (void)onPresetItem:(UIBarButtonItem *)item {
    [self.view endEditing:YES];
    OSETDemoMediaAccount *account = [[OSETDemoConfig sharedConfig] runningAccount];
    NSArray<OSETDemoSlotPreset *> *presets = [account presetsForAdType:self.adType];
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"选择预设广告位"
                                                                  message:[NSString stringWithFormat:@"%@ · %@", account.name, self.title]
                                                           preferredStyle:UIAlertControllerStyleActionSheet];
    __weak typeof(self) weakSelf = self;
    for (OSETDemoSlotPreset *preset in presets) {
        NSString *title = [NSString stringWithFormat:@"%@ · %@ · %@", account.name, preset.name, [self shortSlotId:preset.slotId]];
        [sheet addAction:[UIAlertAction actionWithTitle:title style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            [weakSelf applySlotId:preset.slotId];
        }]];
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    sheet.popoverPresentationController.barButtonItem = item;
    [self presentViewController:sheet animated:YES completion:nil];
}

- (void)applySlotId:(NSString *)slotId {
    self.slotId = slotId;
    [[OSETDemoConfig sharedConfig] setSlotId:slotId forAdType:self.adType];
    [self logInfo:@"切换广告位：%@", slotId];
}



- (void)onShowButton {
    [self.view endEditing:YES];
    NSString *slotId = self.slotId;
    if (slotId.length == 0) {
        [self logFailure:@"广告位 ID 为空，无法请求"];
        return;
    }
    [self logInfo:@"请求广告位 %@", slotId];
    [self showAd];
}

- (void)onPlayButton {
    [self.view endEditing:YES];
    [self logInfo:@"展示广告"];
    [self playAd];
}

- (void)appendLogWithFormat:(NSString *)format arguments:(va_list)arguments level:(OSETDemoLogLevel)level {
    if (format.length == 0) {
        return;
    }
    NSString *text = [[NSString alloc] initWithFormat:format arguments:arguments];
    [self.logView appendLog:text level:level];
}

- (NSString *)storedSlotId {
    if (_slotId.length > 0) {
        return _slotId;
    }
    return [[OSETDemoConfig sharedConfig] slotIdForAdType:self.adType] ?: @"";
}

- (NSString *)shortSlotId:(NSString *)slotId {
    if (slotId.length <= 8) {
        return slotId ?: @"";
    }
    return [slotId substringFromIndex:slotId.length - 8];
}

- (NSString *)trim:(NSString *)text {
    if (![text isKindOfClass:[NSString class]]) {
        return @"";
    }
    return [text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
}

- (UIButton *)makeButtonWithTitle:(NSString *)title action:(SEL)action primary:(BOOL)primary {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    [button setTitle:title forState:UIControlStateNormal];
    button.titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
    button.layer.cornerRadius = 10;
    button.layer.masksToBounds = YES;
    if (primary) {
        button.backgroundColor = [UIColor systemBlueColor];
        [button setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    } else {
        button.backgroundColor = [[UIColor systemBlueColor] colorWithAlphaComponent:0.14];
        [button setTitleColor:[UIColor systemBlueColor] forState:UIControlStateNormal];
    }
    [button addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    return button;
}

// MARK: - delegate
// MARK: UITextFieldDelegate

- (void)textFieldDidEndEditing:(UITextField *)textField {
    NSString *typed = [self trim:textField.text];
    textField.text = typed;
    if (typed.length > 0) {
        _slotId = typed;
        [[OSETDemoConfig sharedConfig] setSlotId:typed forAdType:self.adType];
    } else {
        textField.text = [self storedSlotId];
    }
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    return YES;
}

// MARK: - lazy

- (UITextField *)textField {
    if (!_textField) {
        _textField = [[UITextField alloc] init];
        _textField.font = [UIFont monospacedDigitSystemFontOfSize:14 weight:UIFontWeightRegular];
        _textField.delegate = self;
        _textField.textColor = [OSETDemoTheme primaryTextColor];
        _textField.placeholder = @"请输入广告位 ID";
        _textField.borderStyle = UITextBorderStyleNone;
        _textField.clearButtonMode = UITextFieldViewModeWhileEditing;
        _textField.returnKeyType = UIReturnKeyDone;
        _textField.autocorrectionType = UITextAutocorrectionTypeNo;
        _textField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    }
    return _textField;
}

- (UIButton *)showBtn {
    if (!_showBtn) {
        _showBtn = [self makeButtonWithTitle:self.requestActionTitle.length > 0 ? self.requestActionTitle : @"请求广告"
                                     action:@selector(onShowButton)
                                    primary:YES];
        _showBtn.accessibilityIdentifier = @"demo.ad.request";
    }
    return _showBtn;
}

- (UIButton *)playBtn {
    if (!_playBtn) {
        _playBtn = [self makeButtonWithTitle:self.playActionTitle.length > 0 ? self.playActionTitle : @"展示广告"
                                     action:@selector(onPlayButton)
                                    primary:NO];
        _playBtn.accessibilityIdentifier = @"demo.ad.show";
    }
    return _playBtn;
}

@end
