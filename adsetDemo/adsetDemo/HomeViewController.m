#import "HomeViewController.h"
#import "AdExampleViewController.h"
#import <OSETSDK/OSETSDK.h>

// 对外示例账号和配套广告位。接入自己的应用时请一起替换。
static NSString * const DemoAppID = @"31DC084BB6B04838";

static NSString *DemoSlotID(Class example) {
    if (example == SplashViewController.class) return @"18666EAA65EC1969E90E982DCA2CB2DD";
    if (example == BannerViewController.class) return @"7B2BD37383E008B422C93486EACEA11D";
    if (example == InterstitialViewController.class) return @"351C1A89F8AE79DF62C1B1165A5EAFCC";
    if (example == RewardViewController.class) return @"E80DABEF5FD288492D4A9D05BF84E417";
    if (example == TemplateViewController.class || example == NativeViewController.class) {
        return @"921DE1BF1B3F06838AE04233A42B01F1";
    }
    return nil;
}

@interface HomeViewController ()
@property (nonatomic, strong) UITextField *appIDField;
@property (nonatomic, strong) UIButton *startButton;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, assign) BOOL ready;
@property (nonatomic, copy) NSArray<Class> *examples;
@end

@implementation HomeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"adsetDemo";
    self.navigationController.navigationBar.prefersLargeTitles = YES;
    self.examples = @[SplashViewController.class, BannerViewController.class,
                      InterstitialViewController.class, RewardViewController.class,
                      TemplateViewController.class, NativeViewController.class];
    self.tableView.rowHeight = 54;
    self.tableView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;

    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 164)];
    self.appIDField = [[UITextField alloc] init];
    self.appIDField.text = DemoAppID;
    self.appIDField.placeholder = @"媒体 ID（App ID）";
    self.appIDField.borderStyle = UITextBorderStyleRoundedRect;
    self.appIDField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    self.appIDField.autocorrectionType = UITextAutocorrectionTypeNo;
    self.appIDField.clearButtonMode = UITextFieldViewModeWhileEditing;
    [self.appIDField addTarget:self action:@selector(startSDK) forControlEvents:UIControlEventEditingDidEndOnExit];
    [header addSubview:self.appIDField];

    self.startButton = [UIButton buttonWithConfiguration:UIButtonConfiguration.filledButtonConfiguration
                                           primaryAction:nil];
    [self.startButton setTitle:@"初始化 SDK" forState:UIControlStateNormal];
    [self.startButton addTarget:self action:@selector(startSDK) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:self.startButton];

    self.statusLabel = [[UILabel alloc] init];
    self.statusLabel.font = [UIFont systemFontOfSize:14];
    self.statusLabel.textColor = UIColor.secondaryLabelColor;
    self.statusLabel.numberOfLines = 2;
    self.statusLabel.text = @"初始化成功后，选择下方的广告类型。";
    [header addSubview:self.statusLabel];
    self.tableView.tableHeaderView = header;
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat width = self.tableView.tableHeaderView.bounds.size.width - 40;
    self.appIDField.frame = CGRectMake(20, 8, width, 44);
    self.startButton.frame = CGRectMake(20, 64, width, 46);
    self.statusLabel.frame = CGRectMake(20, 118, width, 42);
}

/** 在宿主完成必要的隐私告知和授权后初始化。 */
- (void)startSDK {
    NSString *appID = [self.appIDField.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (!self.startButton.enabled) return;
    if (!appID.length) {
        self.statusLabel.text = @"请输入媒体 App ID";
        return;
    }
    [self.view endEditing:YES];
    self.appIDField.text = appID;
    self.appIDField.enabled = NO;
    self.startButton.enabled = NO;
    self.statusLabel.text = @"正在初始化…";
    OSETSettings.shared.locationCollectionEnabled = NO;
    [OSETManager configureWithAppId:appID completion:^(BOOL success, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            self.ready = success;
            self.appIDField.enabled = !success;
            self.startButton.enabled = !success;
            self.statusLabel.text = success ? @"初始化成功，请选择广告类型。" : error.localizedDescription;
            [self.tableView reloadData];
        });
    }];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.examples.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"format"];
    if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"format"];
    UIListContentConfiguration *content = cell.defaultContentConfiguration;
    content.text = [self.examples[indexPath.row] formatName];
    content.textProperties.color = self.ready ? UIColor.labelColor : UIColor.secondaryLabelColor;
    cell.contentConfiguration = content;
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (!self.ready) {
        if (self.presentedViewController) return;
        [self.view endEditing:YES];
        NSString *title = self.startButton.enabled ? @"请先初始化 SDK" : @"SDK 正在初始化，请稍候";
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:title
                                                                      message:nil
                                                               preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"知道了" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
        return;
    }

    Class example = self.examples[indexPath.row];
    AdExampleViewController *page = [example new];
    if ([self.appIDField.text isEqualToString:DemoAppID]) {
        page.defaultSlotID = DemoSlotID(example);
    }
    [self.navigationController pushViewController:page animated:YES];
}

@end
