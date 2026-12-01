//
//  ViewController.m
//  YhsADSProject
//
//  Created by 熊俊 on 2019/10/29.
//  Copyright © 2019 熊俊. All rights reserved.
//

#import "ViewController.h"
#import "BaseViewController.h"
#import "OSETDemoConfig.h"
#import "OSETDemoSlotPresets.h"
#import "OSETDemoTheme.h"
#import "RewardVideoViewController.h"
#import "InterstitialViewController.h"
#import "BannerViewController.h"
#import "SplashViewController.h"
#import "NativeViewController.h"
#import "NativeDataViewController.h"

static NSString *const kOSETDemoHomeCellId = @"OSETDemoHomeCell";

// MARK: - OSETDemoHomeEntry

@interface OSETDemoHomeEntry : NSObject

@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *subtitle;
@property (nonatomic, copy) NSString *symbolName;
@property (nonatomic, copy) OSETDemoAdType adType;
@property (nonatomic, assign) Class viewControllerClass;

@end

@implementation OSETDemoHomeEntry

+ (instancetype)entryWithTitle:(NSString *)title
                      subtitle:(NSString *)subtitle
                        symbol:(NSString *)symbolName
                        adType:(OSETDemoAdType)adType
                    controller:(Class)viewControllerClass {
    OSETDemoHomeEntry *entry = [[OSETDemoHomeEntry alloc] init];
    entry.title = title;
    entry.subtitle = subtitle;
    entry.symbolName = symbolName;
    entry.adType = adType;
    entry.viewControllerClass = viewControllerClass;
    return entry;
}

@end

// MARK: - OSETDemoHomeSection

@interface OSETDemoHomeSection : NSObject

@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSArray<OSETDemoHomeEntry *> *entries;

@end

@implementation OSETDemoHomeSection

+ (instancetype)sectionWithTitle:(NSString *)title
                         entries:(NSArray<OSETDemoHomeEntry *> *)entries {
    OSETDemoHomeSection *section = [[OSETDemoHomeSection alloc] init];
    section.title = title;
    section.entries = entries;
    return section;
}

@end

// MARK: - ViewController

@interface ViewController ()<UITableViewDelegate, UITableViewDataSource>

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, copy) NSArray<OSETDemoHomeSection *> *sections;

@end

@implementation ViewController

// MARK: - life cycle

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = [OSETDemoConfig demoDisplayName];
    self.view.backgroundColor = [OSETDemoTheme pageBackgroundColor];
    self.sections = [self buildSections];
    [self.view addSubview:self.tableView];
    self.tableView.frame = self.view.bounds;
    self.tableView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
}

// MARK: - private

- (NSArray<OSETDemoHomeSection *> *)buildSections {
    OSETDemoHomeSection *splashSection =
    [OSETDemoHomeSection sectionWithTitle:@"开屏"
                                  entries:@[
        [OSETDemoHomeEntry entryWithTitle:@"开屏"
                                subtitle:@"OSETSplashAd"
                                  symbol:@"rectangle.portrait"
                                  adType:OSETDemoAdTypeSplash
                              controller:[SplashViewController class]]
    ]];

    OSETDemoHomeSection *interstitialSection =
    [OSETDemoHomeSection sectionWithTitle:@"插屏"
                                  entries:@[
        [OSETDemoHomeEntry entryWithTitle:@"插屏"
                                subtitle:@"OSETInterstitialAd"
                                  symbol:@"rectangle.center.inset.filled"
                                  adType:OSETDemoAdTypeInterstitial
                              controller:[InterstitialViewController class]]
    ]];

    OSETDemoHomeSection *rewardSection =
    [OSETDemoHomeSection sectionWithTitle:@"激励视频"
                                  entries:@[
        [OSETDemoHomeEntry entryWithTitle:@"激励视频"
                                subtitle:@"OSETRewardVideoAd"
                                  symbol:@"gift"
                                  adType:OSETDemoAdTypeRewardVideo
                              controller:[RewardVideoViewController class]]
    ]];

    OSETDemoHomeSection *nativeSection =
    [OSETDemoHomeSection sectionWithTitle:@"信息流"
                                  entries:@[
        [OSETDemoHomeEntry entryWithTitle:@"信息流模板"
                                subtitle:@"OSETNativeAd"
                                  symbol:@"list.bullet.below.rectangle"
                                  adType:OSETDemoAdTypeNative
                              controller:[NativeViewController class]],
        [OSETDemoHomeEntry entryWithTitle:@"信息流自渲染"
                                subtitle:@"OSETNativeDataAd"
                                  symbol:@"paintbrush"
                                  adType:OSETDemoAdTypeNativeData
                              controller:[NativeDataViewController class]],
        [OSETDemoHomeEntry entryWithTitle:@"Banner"
                                subtitle:@"OSETBannerAd"
                                  symbol:@"rectangle.grid.1x2"
                                  adType:OSETDemoAdTypeBanner
                              controller:[BannerViewController class]],
    ]];

    return @[splashSection, interstitialSection, rewardSection, nativeSection];
}

- (OSETDemoHomeEntry *)entryAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section >= self.sections.count) {
        return nil;
    }
    OSETDemoHomeSection *section = self.sections[indexPath.section];
    if (indexPath.row >= section.entries.count) {
        return nil;
    }
    return section.entries[indexPath.row];
}

// MARK: - delegate
// MARK: UITableViewDataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.sections.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.sections[section].entries.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:kOSETDemoHomeCellId];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:kOSETDemoHomeCellId];
    }
    OSETDemoHomeEntry *entry = [self entryAtIndexPath:indexPath];
    cell.textLabel.text = entry.title;
    cell.detailTextLabel.text = entry.subtitle;
    cell.detailTextLabel.textColor = [OSETDemoTheme secondaryTextColor];
    cell.imageView.image = [OSETDemoTheme symbolImageNamed:entry.symbolName];
    cell.imageView.tintColor = [UIColor systemBlueColor];
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;

    /** 将广告入口作为完整的无障碍按钮展示。 */
    cell.isAccessibilityElement = YES;
    cell.accessibilityTraits = UIAccessibilityTraitButton;
    cell.accessibilityLabel = entry.title;
    cell.accessibilityIdentifier = [NSString stringWithFormat:@"demo.home.cell.%@", entry.title];
    return cell;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return self.sections[section].title;
}

// MARK: UITableViewDelegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    OSETDemoHomeEntry *entry = [self entryAtIndexPath:indexPath];
    if (!entry.viewControllerClass) {
        return;
    }
    UIViewController *viewController = [[entry.viewControllerClass alloc] init];
    viewController.title = entry.title;
    viewController.hidesBottomBarWhenPushed = YES;
    if ([viewController isKindOfClass:[BaseViewController class]]) {
        ((BaseViewController *)viewController).adType = entry.adType;
    }
    [self.navigationController pushViewController:viewController animated:YES];
}

// MARK: - lazy

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:[OSETDemoTheme groupedTableViewStyle]];
        _tableView.backgroundColor = [OSETDemoTheme pageBackgroundColor];
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.rowHeight = 48;
    }
    return _tableView;
}

@end
