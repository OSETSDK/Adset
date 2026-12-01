//
//  OSETDemoFeedViewController.m
//  OSETSDKDemo
//
//  信息流类广告 Demo 基类：内置占位列表 + 可调整的广告插入位置
//

#import "OSETDemoFeedViewController.h"
#import "OSETDemoFeedAdCell.h"
#import "OSETDemoFeedCell.h"
#import "OSETDemoTheme.h"

static NSString *const kOSETDemoFeedCellId = @"OSETDemoFeedCell";
static NSString *const kOSETDemoFeedAdCellId = @"OSETDemoFeedAdCell";

@interface OSETDemoFeedViewController ()<UITableViewDelegate, UITableViewDataSource>

@property (nonatomic, strong) UITableView *tableView;

@end

@implementation OSETDemoFeedViewController

// MARK: - init

- (instancetype)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil {
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        _adIndex = 3;
        _feedRowCount = 20;
        _adPlaceholderHeight = 92;
    }
    return self;
}

// MARK: - life cycle

- (void)viewDidLoad {
    [super viewDidLoad];
    [self.contentView addSubview:self.tableView];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    self.tableView.frame = self.contentView.bounds;
}

// MARK: - public

- (void)reloadFeed {
    [self.tableView reloadData];
}

// MARK: - override

- (NSArray<UIBarButtonItem *> *)additionalRightBarButtonItems {
    return @[[[UIBarButtonItem alloc] initWithTitle:@"位置"
                                              style:UIBarButtonItemStylePlain
                                             target:self
                                             action:@selector(onAdIndexItem:)]];
}

// MARK: - accessor

- (void)setAdView:(UIView *)adView {
    if (_adView == adView) {
        return;
    }
    [_adView removeFromSuperview];
    _adView = adView;
    [self reloadFeed];
}

- (void)setAdIndex:(NSInteger)adIndex {
    _adIndex = MAX(1, MIN(adIndex, self.feedRowCount));
    if (self.isViewLoaded) {
        [self reloadFeed];
    }
}

// MARK: - private

- (NSInteger)adRow {
    return MAX(0, MIN(self.adIndex - 1, self.feedRowCount - 1));
}

- (BOOL)isAdRow:(NSIndexPath *)indexPath {
    return indexPath.row == [self adRow];
}

- (NSInteger)contentIndexForRow:(NSInteger)row {
    return row < [self adRow] ? row + 1 : row;
}

- (CGFloat)adRowHeight {
    CGFloat height = self.adView.bounds.size.height;
    if (self.adView && height > 0) {
        return height + 12;
    }
    return self.adPlaceholderHeight;
}

- (void)onAdIndexItem:(UIBarButtonItem *)item {
    [self.view endEditing:YES];
    UIAlertController *alert =
    [UIAlertController alertControllerWithTitle:@"广告插入位置"
                                       message:[NSString stringWithFormat:@"列表共 %ld 行，输入 1 - %ld", (long)self.feedRowCount, (long)self.feedRowCount]
                                preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.text = [NSString stringWithFormat:@"%ld", (long)self.adIndex];
        textField.keyboardType = UIKeyboardTypeNumberPad;
        textField.clearButtonMode = UITextFieldViewModeWhileEditing;
    }];
    __weak typeof(self) weakSelf = self;
    [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        NSString *text = alert.textFields.firstObject.text ?: @"";
        NSInteger value = text.integerValue;
        if (value <= 0) {
            [weakSelf logFailure:@"位置需要是大于 0 的整数"];
            return;
        }
        weakSelf.adIndex = value;
        [weakSelf logInfo:@"广告插入位置：第 %ld 条", (long)weakSelf.adIndex];
        [weakSelf scrollToAdRow];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)scrollToAdRow {
    NSIndexPath *indexPath = [NSIndexPath indexPathForRow:[self adRow] inSection:0];
    [self.tableView scrollToRowAtIndexPath:indexPath
                          atScrollPosition:UITableViewScrollPositionMiddle
                                  animated:YES];
}

// MARK: - delegate
// MARK: UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.feedRowCount;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if ([self isAdRow:indexPath]) {
        OSETDemoFeedAdCell *cell = [tableView dequeueReusableCellWithIdentifier:kOSETDemoFeedAdCellId];
        [cell configureWithAdView:self.adView index:self.adIndex];
        return cell;
    }
    OSETDemoFeedCell *cell = [tableView dequeueReusableCellWithIdentifier:kOSETDemoFeedCellId];
    [cell configureWithIndex:[self contentIndexForRow:indexPath.row]];
    return cell;
}

// MARK: UITableViewDelegate

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return [self isAdRow:indexPath] ? [self adRowHeight] : [OSETDemoFeedCell cellHeight];
}

// MARK: - lazy

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.backgroundColor = [OSETDemoTheme pageBackgroundColor];
        _tableView.separatorInset = UIEdgeInsetsMake(0, 52, 0, 0);
        _tableView.separatorColor = [OSETDemoTheme cardBackgroundColor];
        _tableView.tableFooterView = [[UIView alloc] init];
        _tableView.showsVerticalScrollIndicator = NO;
        [_tableView registerClass:[OSETDemoFeedCell class] forCellReuseIdentifier:kOSETDemoFeedCellId];
        [_tableView registerClass:[OSETDemoFeedAdCell class] forCellReuseIdentifier:kOSETDemoFeedAdCellId];
    }
    return _tableView;
}

@end
