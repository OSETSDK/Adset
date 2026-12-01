//
//  OSETDemoSettingsViewController.m
//  OSETSDKDemo
//
//  设置页
//

#import "OSETDemoSettingsViewController.h"
#import <Adset/OSETSDK.h>
#import <AdSupport/AdSupport.h>
#import <CoreLocation/CoreLocation.h>
#import <AppTrackingTransparency/AppTrackingTransparency.h>
#import "OSETDemoConfig.h"
#import "OSETDemoSettingItem.h"
#import "OSETDemoTheme.h"

static NSString *const kOSETDemoSettingCellId = @"OSETDemoSettingCell";

@interface OSETDemoSettingsViewController ()<UITableViewDelegate, UITableViewDataSource, CLLocationManagerDelegate>

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, copy) NSArray<OSETDemoSettingSection *> *sections;
/** Demo独立请求系统定位授权的管理器，由页面持有；不主动启动定位采集。 */
@property (nonatomic, strong) CLLocationManager *locationManager;

@end

@implementation OSETDemoSettingsViewController

// MARK: - life cycle

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Settings";
    self.view.backgroundColor = [OSETDemoTheme pageBackgroundColor];
    self.sections = [self buildSections];
    [self.view addSubview:self.tableView];
    self.tableView.frame = self.view.bounds;
    self.tableView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(refreshAuthorizationState:)
                                               name:UIApplicationDidBecomeActiveNotification object:nil];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.tableView reloadData];
}

/** 从系统设置返回后刷新授权展示，不将系统权限与SDK开关合并。 */
- (void)refreshAuthorizationState:(NSNotification *)notification {
    [self.tableView reloadData];
}

// MARK: - private

+ (void)oset_applyAppId:(NSString *)appId {
    NSString *trimmed = [appId stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (trimmed.length == 0) {
        return;
    }
    // configure 幂等：首次安装 setupSuccess=NO 会真正初始化；已初始化过则直接 return（切账户仍需重启）。
    OSETDemoConfig *config = [OSETDemoConfig sharedConfig];
    [config applyPrivacySwitchesToSDK];
    [OSETManager configure:trimmed];
    if (config.launchAppId.length == 0) {
        // 首次安装立即初始化后，把「运行中 AppID」冻结为新值，
        // 否则同 session 再切账户时 launchAppId 仍是空，needsRelaunch 判不出来、漏掉重启提示。
        [config freezeLaunchAppId];
    }
}

- (NSArray<OSETDemoSettingSection *> *)buildSections {
    NSMutableArray<NSDictionary *> *accountOptions = [NSMutableArray array];
    for (OSETDemoMediaAccount *account in [OSETDemoSlotPresets allAccounts]) {
        [accountOptions addObject:@{@"title": account.name, @"value": account.appId, @"enabled": @YES}];
    }

    OSETDemoSettingItem *accountItem =
    [OSETDemoSettingItem pickerItemWithTitle:@"媒体账户"
                                       value:^NSString * {
        NSString *appId = [OSETDemoConfig sharedConfig].appId;
        if (appId.length == 0) {
            return @"未选择";
        }
        OSETDemoMediaAccount *account = [OSETDemoConfig sharedConfig].pendingAccount;
        return account ? account.name : @"自定义";
    }
                                     options:accountOptions
                                      commit:^(NSString *value) {
        OSETDemoMediaAccount *account = [OSETDemoSlotPresets accountMatchingAppId:value];
        if (account) {
            [[OSETDemoConfig sharedConfig] selectAccount:account];
            [OSETDemoSettingsViewController oset_applyAppId:account.appId];
        }
    }];

    OSETDemoSettingItem *appIdItem =
    [OSETDemoSettingItem editableItemWithTitle:@"SDK AppID"
                                        value:^NSString * {
        return [OSETDemoConfig sharedConfig].appId;
    }
                                  placeholder:@"填写后台分配的媒体 AppID"
                                       commit:^(NSString *value) {
        [OSETDemoConfig sharedConfig].appId = value;
        [OSETDemoSettingsViewController oset_applyAppId:value];
    }];

    OSETDemoSettingSection *sdkSection =
    [OSETDemoSettingSection sectionWithTitle:@"SDK 配置"
                                       items:accountOptions.count ? @[accountItem, appIdItem] : @[appIdItem]
                                      footer:^NSString * {
        NSString *firstLaunch = accountOptions.count
            ? @"首次启动使用示例媒体账户和广告位，可按需修改。"
            : @"首次启动请填写媒体 AppID 和各格式的广告位。";
        NSMutableString *footer = [NSMutableString stringWithString:firstLaunch];
        [footer appendString:@"修改已初始化的 AppID 后需重启。切换媒体账户会清空原有广告位。"];
        OSETDemoConfig *current = [OSETDemoConfig sharedConfig];
        if (current.needsRelaunchToApplyAppId) {
            OSETDemoMediaAccount *running = current.runningAccount;
            [footer appendFormat:@"\n当前运行中：%@(%@)", running ? running.name : @"自定义", current.launchAppId];
        }
        return footer;
    }];

    OSETDemoSettingItem *versionItem =
    [OSETDemoSettingItem infoItemWithTitle:@"SDK 版本" value:^NSString * {
        return [OSETManager version] ?: @"-";
    }];

    OSETDemoSettingItem *packageItem =
    [OSETDemoSettingItem infoItemWithTitle:@"包类型" value:^NSString * {
        return [OSETDemoConfig sdkPackageName];
    }];

    OSETDemoSettingSection *aboutSection =
    [OSETDemoSettingSection sectionWithTitle:@"关于" items:@[versionItem, packageItem] footer:nil];

    NSMutableArray<OSETDemoSettingSection *> *sections = [NSMutableArray arrayWithArray:@[sdkSection, [self buildPrivacySection], [self buildUserSection], aboutSection]];
    [sections addObject:[self buildAuthorizationSection]];
    return sections;
}

/** 沿用老Demo的隐私选项和默认值，通过新SDK设置接口应用，SSID不迁移。 */
- (OSETDemoSettingSection *)buildPrivacySection {
    __weak typeof(self) weakSelf = self;
    NSArray *onOffOptions = @[@{@"title": @"开启（默认）", @"value": @"on", @"enabled": @YES},
                              @{@"title": @"关闭", @"value": @"off", @"enabled": @YES}];
    OSETDemoSettingItem *shakeItem = [OSETDemoSettingItem pickerItemWithTitle:@"摇一摇/扭一扭" value:^NSString *{
        return OSETDemoConfig.sharedConfig.disableShake ? @"屏蔽" : @"允许（默认）";
    } options:@[@{@"title": @"允许（默认）", @"value": @"allow", @"enabled": @YES},
                @{@"title": @"屏蔽", @"value": @"block", @"enabled": @YES}] commit:^(NSString *value) {
        OSETDemoConfig.sharedConfig.disableShake = [value isEqualToString:@"block"];
        [weakSelf applyPrivacySwitchAndToast:@"摇一摇/扭一扭"];
    }];
    OSETDemoSettingItem *personalAdsItem = [OSETDemoSettingItem pickerItemWithTitle:@"个性化广告(IDFA)" value:^NSString *{
        return OSETDemoConfig.sharedConfig.isEnablePersonalAds ? @"开启（默认）" : @"关闭";
    } options:onOffOptions commit:^(NSString *value) {
        OSETDemoConfig.sharedConfig.isEnablePersonalAds = [value isEqualToString:@"on"];
        [weakSelf applyPrivacySwitchAndToast:@"个性化广告(IDFA)"];
    }];
    OSETDemoSettingItem *locationItem = [OSETDemoSettingItem pickerItemWithTitle:@"经纬度" value:^NSString *{
        return OSETDemoConfig.sharedConfig.isEnableLocation ? @"开启（默认）" : @"关闭";
    } options:onOffOptions commit:^(NSString *value) {
        OSETDemoConfig.sharedConfig.isEnableLocation = [value isEqualToString:@"on"];
        [weakSelf applyPrivacySwitchAndToast:@"经纬度"];
    }];
    OSETDemoSettingItem *locationStatus = [OSETDemoSettingItem infoItemWithTitle:@"系统定位授权" value:^NSString *{
        return [OSETDemoSettingsViewController locationAuthorizationDescription];
    }];
    OSETDemoSettingItem *requestLocation = [OSETDemoSettingItem actionItemWithTitle:@"请求系统定位权限" destructive:NO action:^{
        [weakSelf requestLocationAuthorization];
    }];
    OSETDemoSettingItem *attStatus = [OSETDemoSettingItem infoItemWithTitle:@"系统跟踪授权(ATT)" value:^NSString *{
        if (@available(iOS 14, *)) {
            return [OSETDemoSettingsViewController oset_displayNameForATTStatus:ATTrackingManager.trackingAuthorizationStatus];
        }
        return ASIdentifierManager.sharedManager.isAdvertisingTrackingEnabled ? @"已允许" : @"已限制";
    }];
    return [OSETDemoSettingSection sectionWithTitle:@"隐私开关"
        items:@[shakeItem, personalAdsItem, locationItem, locationStatus, requestLocation, attStatus] footer:^NSString *{
        return @"修改后立即应用并保存，下次冷启动会在SDK初始化前恢复。默认摇一摇/扭一扭允许，个性化广告和经纬度开启。\n"
                @"禁摇影响后续交互判断，已展示广告不强制重绘；其他设置按SDK现有规则作用于后续采集和请求，已发请求不追溯。\n"
                @"SDK开关与系统授权独立；开启采集不会自动取得ATT或定位权限，请通过对应授权入口操作。";
    }];
}

/** 保存的配置立即交给SDK；运行中生效方式沿用SDK现有规则。 */
- (void)applyPrivacySwitchAndToast:(NSString *)title {
    [OSETDemoConfig.sharedConfig applyPrivacySwitchesToSDK];
    [self showToast:[NSString stringWithFormat:@"%@ 已应用并保存，下次启动自动恢复", title]];
}

/** 展示真实系统授权，与主动采集开关分开。 */
+ (NSString *)locationAuthorizationDescription {
    switch (CLLocationManager.authorizationStatus) {
        case kCLAuthorizationStatusNotDetermined: return @"尚未请求";
        case kCLAuthorizationStatusRestricted: return @"系统限制";
        case kCLAuthorizationStatusDenied: return @"已拒绝";
        case kCLAuthorizationStatusAuthorizedAlways: return @"始终允许";
        case kCLAuthorizationStatusAuthorizedWhenInUse: return @"使用期间允许";
    }
    return @"未知";
}

/** 仅申请使用期间授权，拒绝或受限时引导系统设置，不启动位置采集。 */
- (void)requestLocationAuthorization {
    CLAuthorizationStatus status = CLLocationManager.authorizationStatus;
    if (status == kCLAuthorizationStatusDenied || status == kCLAuthorizationStatusRestricted) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"系统定位权限未开放"
            message:@"请到系统设置中允许 Demo 使用定位；系统限制需解除后再使用。" preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
        [alert addAction:[UIAlertAction actionWithTitle:@"打开设置" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            [UIApplication.sharedApplication openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];
        }]];
        [self presentViewController:alert animated:YES completion:nil];
    } else if (status == kCLAuthorizationStatusNotDetermined) {
        if (!self.locationManager) {
            self.locationManager = [[CLLocationManager alloc] init];
            self.locationManager.delegate = self;
        }
        [self.locationManager requestWhenInUseAuthorization];
    } else {
        [self.tableView reloadData];
        [self showToast:[NSString stringWithFormat:@"系统定位授权：%@", [OSETDemoSettingsViewController locationAuthorizationDescription]]];
    }
}

/** iOS14及以上授权变更后更新页面。 */
- (void)locationManagerDidChangeAuthorization:(CLLocationManager *)manager {
    [self.tableView reloadData];
}

/** 兼容iOS13授权变更回调。 */
- (void)locationManager:(CLLocationManager *)manager didChangeAuthorizationStatus:(CLAuthorizationStatus)status {
    [self.tableView reloadData];
}

- (OSETDemoSettingSection *)buildAuthorizationSection {
    __weak typeof(self) weakSelf = self;

    OSETDemoSettingItem *attItem =
    [OSETDemoSettingItem actionItemWithTitle:@"请求 IDFA 授权 (ATT)" destructive:NO action:^{
        [weakSelf requestIDFAAuthorization];
    }];

    return [OSETDemoSettingSection sectionWithTitle:@"系统授权"
                                              items:@[attItem]
                                             footer:^NSString * {
        return @"ATT 授权系统只允许弹一次,已授权/已拒绝后点击会引导去系统设置。";
    }];
}

// MARK: - IDFA / ATT

- (void)requestIDFAAuthorization {
    if (@available(iOS 14, *)) {
        ATTrackingManagerAuthorizationStatus status = ATTrackingManager.trackingAuthorizationStatus;
        // 系统弹框每个 App 只出一次:状态一旦离开 NotDetermined,requestTracking... 会立刻回调原状态、不弹框。
        // 这时候只能引导去系统设置改,否则用户会以为按钮坏了。
        if (status != ATTrackingManagerAuthorizationStatusNotDetermined) {
            [self presentATTSettingsGuideForStatus:status];
            return;
        }
        __weak typeof(self) weakSelf = self;
        [ATTrackingManager requestTrackingAuthorizationWithCompletionHandler:^(ATTrackingManagerAuthorizationStatus newStatus) {
            // 回调不保证在主线程。
            dispatch_async(dispatch_get_main_queue(), ^{
                [weakSelf.tableView reloadData];
                [weakSelf showToast:[NSString stringWithFormat:@"ATT 授权:%@",
                                      [OSETDemoSettingsViewController oset_displayNameForATTStatus:newStatus]]];
            });
        }];
    } else {
        [self showToast:@"iOS 14 以下无需 ATT 授权,IDFA 直接可读"];
    }
}

- (void)presentATTSettingsGuideForStatus:(ATTrackingManagerAuthorizationStatus)status API_AVAILABLE(ios(14)) {
    NSString *message = [NSString stringWithFormat:@"当前状态:%@\n\n系统授权弹框每个 App 只会出现一次,"
                          @"现在只能到「设置 > 隐私与安全性 > 跟踪」里改。",
                          [OSETDemoSettingsViewController oset_displayNameForATTStatus:status]];
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"无法再次弹出授权框"
                                                                  message:message
                                                           preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"去设置" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        NSURL *url = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
        if ([[UIApplication sharedApplication] canOpenURL:url]) {
            [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
        }
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

+ (NSString *)oset_displayNameForATTStatus:(ATTrackingManagerAuthorizationStatus)status API_AVAILABLE(ios(14)) {
    switch (status) {
        case ATTrackingManagerAuthorizationStatusNotDetermined: return @"未询问";
        case ATTrackingManagerAuthorizationStatusRestricted:    return @"受限(家长控制等)";
        case ATTrackingManagerAuthorizationStatusDenied:        return @"已拒绝";
        case ATTrackingManagerAuthorizationStatusAuthorized:    return @"已授权";
    }
    return @"未知";
}

- (OSETDemoSettingSection *)buildUserSection {
    __weak typeof(self) weakSelf = self;
    OSETDemoSettingItem *idfaItem =
    [OSETDemoSettingItem copyableItemWithTitle:@"IDFA" value:^NSString * {
        return [weakSelf currentIdfa];
    }];

    return [OSETDemoSettingSection sectionWithTitle:@"用户信息"
                                              items:@[idfaItem]
                                             footer:^NSString * {
        return @"点击可复制。未取得追踪授权时系统返回的是全 0 的 IDFA。";
    }];
}

- (NSString *)currentIdfa {
    NSString *idfa = [[ASIdentifierManager sharedManager].advertisingIdentifier UUIDString];
    return idfa.length > 0 ? idfa : @"-";
}

- (void)copyValueOfItem:(OSETDemoSettingItem *)item {
    NSString *value = [item displayValue];
    if (value.length == 0 || [value isEqualToString:@"-"]) {
        return;
    }
    [UIPasteboard generalPasteboard].string = value;
    [self showToast:[NSString stringWithFormat:@"%@ 已复制", item.title]];
}

- (void)showToast:(NSString *)message {
    UIAlertController *tip = [UIAlertController alertControllerWithTitle:nil
                                                                message:message
                                                         preferredStyle:UIAlertControllerStyleAlert];
    [self presentViewController:tip animated:YES completion:^{
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.8 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [tip dismissViewControllerAnimated:YES completion:nil];
        });
    }];
}

- (nullable OSETDemoSettingItem *)itemAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section >= self.sections.count) {
        return nil;
    }
    OSETDemoSettingSection *section = self.sections[indexPath.section];
    if (indexPath.row >= section.items.count) {
        return nil;
    }
    return section.items[indexPath.row];
}

- (void)presentEditorForItem:(OSETDemoSettingItem *)item {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:item.title
                                                                  message:item.editHint ?: @"修改后下次冷启动生效"
                                                           preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.text = [item displayValue];
        textField.placeholder = item.editPlaceholder;
        textField.clearButtonMode = UITextFieldViewModeWhileEditing;
        textField.autocorrectionType = UITextAutocorrectionTypeNo;
        textField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    }];
    __weak typeof(self) weakSelf = self;
    [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"保存" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        NSString *text = alert.textFields.firstObject.text ?: @"";
        if (item.commitBlock) {
            item.commitBlock(text);
        }
        [weakSelf.tableView reloadData];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)presentPickerForItem:(OSETDemoSettingItem *)item {
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:item.title
                                                                     message:nil
                                                              preferredStyle:UIAlertControllerStyleActionSheet];
    sheet.popoverPresentationController.sourceView = self.view;
    sheet.popoverPresentationController.sourceRect = CGRectMake(self.view.bounds.size.width / 2,
                                                                  self.view.bounds.size.height / 2, 1, 1);
    __weak typeof(self) weakSelf = self;
    for (NSDictionary *option in item.pickerOptions) {
        UIAlertAction *action = [UIAlertAction actionWithTitle:option[@"title"]
                                                          style:UIAlertActionStyleDefault
                                                        handler:^(UIAlertAction *action) {
            NSString *value = option[@"value"] ?: @"";
            if (item.commitBlock) {
                item.commitBlock(value);
            }
            [weakSelf.tableView reloadData];
        }];
        action.enabled = [option[@"enabled"] boolValue];
        [sheet addAction:action];
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:sheet animated:YES completion:nil];
}

// MARK: - delegate
// MARK: UITableViewDataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.sections.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.sections[section].items.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:kOSETDemoSettingCellId];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:kOSETDemoSettingCellId];
    }
    OSETDemoSettingItem *item = [self itemAtIndexPath:indexPath];
    cell.textLabel.text = item.title;
    cell.textLabel.textAlignment = NSTextAlignmentLeft;
    // 每次复用都重置回默认态,否则 Action 行的红色/居中会串到复用到的普通行上。
    cell.textLabel.textColor = [OSETDemoTheme primaryTextColor];
    cell.detailTextLabel.text = [item displayValue];
    cell.detailTextLabel.textColor = [OSETDemoTheme secondaryTextColor];
    cell.detailTextLabel.lineBreakMode = NSLineBreakByTruncatingMiddle;
    switch (item.type) {
        case OSETDemoSettingItemTypeEditableText:
        case OSETDemoSettingItemTypePicker:
            cell.detailTextLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightRegular];
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
            cell.selectionStyle = UITableViewCellSelectionStyleDefault;
            break;
        case OSETDemoSettingItemTypeCopyableInfo:
            cell.detailTextLabel.font = [UIFont monospacedDigitSystemFontOfSize:12 weight:UIFontWeightRegular];
            cell.accessoryType = UITableViewCellAccessoryNone;
            cell.selectionStyle = UITableViewCellSelectionStyleDefault;
            break;
        case OSETDemoSettingItemTypeInfo:
            cell.detailTextLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightRegular];
            cell.accessoryType = UITableViewCellAccessoryNone;
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            break;
        case OSETDemoSettingItemTypeAction:
            cell.detailTextLabel.text = nil;
            cell.textLabel.textAlignment = item.destructive ? NSTextAlignmentCenter : NSTextAlignmentLeft;
            cell.textLabel.textColor = item.destructive ? [UIColor systemRedColor] : [UIColor systemBlueColor];
            cell.accessoryType = UITableViewCellAccessoryNone;
            cell.selectionStyle = UITableViewCellSelectionStyleDefault;
            break;
    }

    /** 将设置项作为完整的无障碍元素，统一展示标题、值和操作。 */
    cell.isAccessibilityElement = YES;
    cell.accessibilityTraits = UIAccessibilityTraitButton;
    cell.accessibilityLabel = item.title;
    cell.accessibilityValue = [item displayValue];
    cell.accessibilityIdentifier = [NSString stringWithFormat:@"demo.settings.cell.%@", item.title];
    return cell;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return self.sections[section].title;
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    OSETDemoSettingSection *item = self.sections[section];
    return item.footerBlock ? item.footerBlock() : nil;
}

// MARK: UITableViewDelegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    OSETDemoSettingItem *item = [self itemAtIndexPath:indexPath];
    if (item.type == OSETDemoSettingItemTypeEditableText) {
        [self presentEditorForItem:item];
    } else if (item.type == OSETDemoSettingItemTypeCopyableInfo) {
        [self copyValueOfItem:item];
    } else if (item.type == OSETDemoSettingItemTypeAction) {
        if (item.actionBlock) {
            item.actionBlock();
        }
    } else if (item.type == OSETDemoSettingItemTypePicker) {
        [self presentPickerForItem:item];
    }
}

// MARK: - lazy

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:[OSETDemoTheme groupedTableViewStyle]];
        _tableView.backgroundColor = [OSETDemoTheme pageBackgroundColor];
        _tableView.delegate = self;
        _tableView.dataSource = self;
    }
    return _tableView;
}

@end
