//
//  NativeDataViewController.m
//  YhsADSProject
//
//  Created by Shens on 15/7/2025.
//  Copyright © 2025 熊俊. All rights reserved.
//

#import "NativeDataViewController.h"
#import <Adset/OSETSDK.h>
#import "OSETDemoRemoteImageView.h"

@interface NativeDataViewController ()<OSETNativeDataAdDelegate, OSETNativeAdRendererDelegate>

@property (nonatomic, strong) OSETNativeDataAd *nativeAd;
@property (nonatomic, strong) OSETNativeAdRenderer *nativeAdRender;

@end

@implementation NativeDataViewController

// MARK: - life cycle

- (void)viewDidLoad {
    [super viewDidLoad];
    self.adPlaceholderHeight = 420;
}

/** 宿主宽度变化后按文字实际高度更新广告行，不裁掉两行描述或行动按钮。 */
- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    UIView *adView = self.adView;
    CGFloat width = MAX(0, CGRectGetWidth(self.view.bounds));
    if (!adView || width == 0 || fabs(CGRectGetWidth(adView.bounds) - width) < 0.5) return;
    CGSize size = [adView systemLayoutSizeFittingSize:CGSizeMake(width, UILayoutFittingCompressedSize.height)
        withHorizontalFittingPriority:UILayoutPriorityRequired verticalFittingPriority:UILayoutPriorityFittingSizeLevel];
    adView.frame = CGRectMake(0, 0, width, size.height);
    [adView setNeedsLayout];
    [adView layoutIfNeeded];
    [self reloadFeed];
}

- (void)dealloc {
    self.nativeAd.delegate = nil;
    self.nativeAdRender.delegate = nil;
    [self.nativeAdRender unregisterDataObject];
    self.nativeAdRender = nil;
    self.nativeAd = nil;
    NSLog(@"NativeDataViewController dealloc");
}

// MARK: - override

- (OSETBaseAd *)makeAdInstance {
    // 新请求替换旧对象后，忽略旧请求的异步回调。
    self.nativeAd.delegate = nil;
    self.nativeAd = [[OSETNativeDataAd alloc] initWithSlotId:self.slotId
                                                        size:CGSizeMake([UIScreen mainScreen].bounds.size.width, 480)
                                          rootViewController:self];
    OSETNativeDataAd *ad = self.nativeAd;
    ad.delegate = self;
    return ad;
}

- (void)normalLoadAd:(OSETBaseAd *)ad {
    [(OSETNativeDataAd *)ad loadAdData];
}

// MARK: - private

- (UIView *)makeAdViewWithDataObject:(OSETNativeDataAdObject *)data {
    self.nativeAdRender.delegate = nil;
    [self.nativeAdRender unregisterDataObject];

    /** 与模板使用相同宿主宽度，不额外叠加Demo卡片左右边距或圆角。 */
    CGFloat width = CGRectGetWidth(self.view.bounds);
    BOOL leftMedia = [data.style isEqualToString:@"1"];
    BOOL horizontal = leftMedia || [data.style isEqualToString:@"2"];
    CGFloat mediaWidth = horizontal ? MIN(144, MAX(0, width * 0.4)) : width;
    UIView *container = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 0)];
    container.backgroundColor = UIColor.whiteColor;
    container.clipsToBounds = YES;

    self.nativeAdRender = [[OSETNativeAdRenderer alloc] init];
    self.nativeAdRender.viewController = self;
    self.nativeAdRender.delegate = self;
    [self.nativeAdRender registerContainerView:container withDataObject:data];

    /** Demo自行展示完整素材；SDK只负责媒体、注册、曝光和点击，不接管宿主排版。 */
    UIView *media = [[UIView alloc] initWithFrame:CGRectMake(0, 0, mediaWidth, horizontal ? 104 : 180)];
    media.backgroundColor = UIColor.blackColor;
    media.clipsToBounds = YES;
    [media.heightAnchor constraintEqualToConstant:horizontal ? 104 : 180].active = YES;
    if (horizontal) [media.widthAnchor constraintEqualToConstant:mediaWidth].active = YES;
    UIView *material;
    if (data.isVideoAd) {
        material = self.nativeAdRender.mediaView;
    } else {
        OSETDemoRemoteImageView *image = [[OSETDemoRemoteImageView alloc] init];
        image.contentMode = UIViewContentModeScaleAspectFit;
        NSString *imageURL = data.imageList.firstObject[@"url"];
        if (imageURL.length == 0) imageURL = data.coverUrl;
        [image loadImageWithURL:imageURL.length > 0 ? [NSURL URLWithString:imageURL] : nil];
        material = image;
    }
    material.frame = media.bounds;
    material.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    if (material) [media addSubview:material];

    UILabel *title = [[UILabel alloc] init];
    title.text = data.title.length ? data.title : data.appName;
    title.font = [UIFont boldSystemFontOfSize:horizontal ? 15 : 16];
    title.textColor = [UIColor colorWithWhite:34/255.0 alpha:1];
    title.numberOfLines = 1;
    title.lineBreakMode = NSLineBreakByTruncatingTail;
    title.hidden = title.text.length == 0;
    UILabel *desc = [[UILabel alloc] init];
    desc.text = data.desc;
    desc.font = [UIFont systemFontOfSize:horizontal ? 12 : 13];
    desc.textColor = [UIColor colorWithWhite:102/255.0 alpha:1];
    desc.numberOfLines = 2;
    desc.lineBreakMode = NSLineBreakByTruncatingTail;
    /** 与模板一致，不使用系统额外的段落断行优化。 */
    if (@available(iOS 14.0, *)) {
        desc.lineBreakStrategy = NSLineBreakStrategyNone;
    }
    desc.hidden = desc.text.length == 0;

    UIButton *action = [UIButton buttonWithType:UIButtonTypeCustom];
    [action setTitle:data.buttonText forState:UIControlStateNormal];
    [action setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    action.titleLabel.font = [UIFont systemFontOfSize:horizontal ? 12 : 13];
    action.titleLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    action.backgroundColor = [UIColor colorWithRed:52/255.0 green:120/255.0 blue:246/255.0 alpha:1];
    action.contentEdgeInsets = UIEdgeInsetsMake(0, 10, 0, 10);
    [action setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    action.layer.cornerRadius = horizontal ? 14 : 16;
    /** 空按钮折叠时允许StackView的隐藏约束优先，避免固定高度冲突。 */
    NSLayoutConstraint *actionHeight = [action.heightAnchor constraintEqualToConstant:horizontal ? 28 : 32];
    actionHeight.priority = UILayoutPriorityRequired - 1;
    actionHeight.active = YES;
    action.hidden = data.buttonText.length == 0;
    UIStackView *buttonRow = [[UIStackView alloc] initWithArrangedSubviews:@[[UIView new], action]];
    buttonRow.hidden = action.hidden;

    /** style=1仅标题预留关闭按钮空间，描述和按钮保持模板的完整文案区宽度。 */
    UIStackView *titleRow = [[UIStackView alloc] initWithArrangedSubviews:@[title]];
    titleRow.layoutMarginsRelativeArrangement = YES;
    titleRow.insetsLayoutMarginsFromSafeArea = NO;
    titleRow.layoutMargins = UIEdgeInsetsMake(0, 0, 0, leftMedia ? 26 : 0);
    titleRow.hidden = title.hidden;
    UIStackView *text = [[UIStackView alloc] initWithArrangedSubviews:@[titleRow, desc, buttonRow]];
    text.axis = UILayoutConstraintAxisVertical;
    text.spacing = horizontal ? 4 : 5;
    [text setCustomSpacing:horizontal ? 6 : 8 afterView:desc];
    text.layoutMarginsRelativeArrangement = YES;
    text.insetsLayoutMarginsFromSafeArea = NO;
    text.layoutMargins = horizontal ? UIEdgeInsetsZero : UIEdgeInsetsMake(10, 12, 10, 12);
    text.hidden = title.hidden && desc.hidden && action.hidden;
    [action.widthAnchor constraintLessThanOrEqualToAnchor:text.layoutMarginsGuide.widthAnchor].active = YES;
    /** 模板按钮最小64pt；极窄宿主仍优先满足可用宽度。 */
    NSLayoutConstraint *actionMinWidth = [action.widthAnchor constraintGreaterThanOrEqualToConstant:64];
    actionMinWidth.priority = UILayoutPriorityRequired - 1;
    actionMinWidth.active = YES;

    UIStackView *layout = [[UIStackView alloc] initWithArrangedSubviews:
        [data.style isEqualToString:@"2"] ? @[text, media] : @[media, text]];
    layout.axis = horizontal ? UILayoutConstraintAxisHorizontal : UILayoutConstraintAxisVertical;
    layout.alignment = horizontal ? UIStackViewAlignmentCenter : UIStackViewAlignmentFill;
    layout.spacing = horizontal ? 10 : 0;
    layout.layoutMarginsRelativeArrangement = horizontal;
    layout.insetsLayoutMarginsFromSafeArea = NO;
    layout.layoutMargins = horizontal ? UIEdgeInsetsMake(8, 8, 8, 8) : UIEdgeInsetsZero;
    layout.translatesAutoresizingMaskIntoConstraints = NO;
    [container addSubview:layout];
    [NSLayoutConstraint activateConstraints:@[
        [layout.leadingAnchor constraintEqualToAnchor:container.leadingAnchor],
        [layout.trailingAnchor constraintEqualToAnchor:container.trailingAnchor],
        [layout.topAnchor constraintEqualToAnchor:container.topAnchor],
        [layout.bottomAnchor constraintEqualToAnchor:container.bottomAnchor]
    ]];

    /** 参考模板组合渠道Logo与“广告”标识；无Logo时仍保留文字，固定贴媒体右下。 */
    BOOL hasAdLogo = data.adIconUrl.length > 0;
    CGFloat badgeTextX = hasAdLogo ? 18 : 2;
    CGFloat badgeWidth = badgeTextX + 21;
    UIView *adBadge = [[UIView alloc] initWithFrame:CGRectMake(mediaWidth - badgeWidth,
        CGRectGetHeight(media.bounds) - 18, badgeWidth, 18)];
    adBadge.backgroundColor = [UIColor colorWithWhite:0.2 alpha:0.4];
    adBadge.layer.cornerRadius = 9;
    adBadge.clipsToBounds = YES;
    adBadge.userInteractionEnabled = NO;
    adBadge.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleTopMargin;
    if (hasAdLogo) {
        OSETDemoRemoteImageView *logo = [[OSETDemoRemoteImageView alloc] initWithFrame:CGRectMake(2, 2, 14, 14)];
        logo.contentMode = UIViewContentModeScaleAspectFit;
        [logo loadImageWithURL:[NSURL URLWithString:data.adIconUrl]];
        [adBadge addSubview:logo];
    }
    UILabel *adLabel = [[UILabel alloc] initWithFrame:CGRectMake(badgeTextX, 0, 21, 18)];
    adLabel.text = @"广告";
    adLabel.font = [UIFont systemFontOfSize:8];
    adLabel.textColor = UIColor.whiteColor;
    adLabel.textAlignment = NSTextAlignmentCenter;
    [adBadge addSubview:adLabel];
    [media addSubview:adBadge];
    /** 是否展示提示由Renderer按热区／摇动配置分别决定，不用isShake代替纯热区能力。 */
    UIView *prompt = self.nativeAdRender.shakeView;
    if (prompt) {
        CGFloat side = horizontal ? 6 : 30;
        /** 提示条与模板保持45pt高、距媒体底边20pt，不占用下方文案空间。 */
        prompt.backgroundColor = [UIColor colorWithWhite:0 alpha:0.5];
        [media addSubview:prompt];
        if ([prompt isKindOfClass:OSETShakeView.class]) {
            ((OSETShakeView *)prompt).tipsLabel.font = [UIFont boldSystemFontOfSize:12];
            [prompt invalidateIntrinsicContentSize];
            prompt.translatesAutoresizingMaskIntoConstraints = NO;
            NSLayoutConstraint *widthWithMargins = [prompt.widthAnchor constraintLessThanOrEqualToAnchor:media.widthAnchor constant:-side * 2];
            widthWithMargins.priority = UILayoutPriorityRequired - 1;
            [NSLayoutConstraint activateConstraints:@[
                [prompt.centerXAnchor constraintEqualToAnchor:media.centerXAnchor],
                [prompt.bottomAnchor constraintEqualToAnchor:media.bottomAnchor constant:-20],
                [prompt.heightAnchor constraintEqualToConstant:45],
                [prompt.widthAnchor constraintLessThanOrEqualToAnchor:media.widthAnchor],
                widthWithMargins,
            ]];
        } else {
            prompt.frame = CGRectMake(side, CGRectGetHeight(media.bounds) - 65, MAX(0, mediaWidth - side * 2), 45);
            prompt.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleTopMargin;
        }
    }
    /** 整个普通卡片及行动按钮注册给SDK，按钮区单独归因，关闭控件不参与推广点击。 */
    [self.nativeAdRender registerClickableViews:@[container, action] creativeViews:action.hidden ? @[] : @[action]];
    UIButton *closeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [closeBtn setTitle:@"×" forState:UIControlStateNormal];
    [closeBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    closeBtn.titleLabel.font = [UIFont systemFontOfSize:22];
    closeBtn.backgroundColor = UIColor.blackColor;
    closeBtn.layer.cornerRadius = 13;
    closeBtn.layer.borderWidth = 0.5;
    closeBtn.layer.borderColor = UIColor.whiteColor.CGColor;
    CGFloat closeMargin = horizontal ? 5 : 6;
    closeBtn.frame = CGRectMake(width - closeMargin - 26, closeMargin, 26, 26);
    closeBtn.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    [container addSubview:closeBtn];
    [self.nativeAdRender registerCloseView:closeBtn];
    CGSize fitting = [container systemLayoutSizeFittingSize:CGSizeMake(width, UILayoutFittingCompressedSize.height)
        withHorizontalFittingPriority:UILayoutPriorityRequired verticalFittingPriority:UILayoutPriorityFittingSizeLevel];
    container.frame = CGRectMake(0, 0, width, fitting.height);
    [container setNeedsLayout];
    [container layoutIfNeeded];

    return container;
}

// MARK: - delegate
// MARK: OSETNativeDataAdDelegate

- (void)nativeDataAdLoadSuccessWithNative:(id)native nativeDataObjects:(NSArray<OSETNativeDataAdObject *> * _Nullable)nativeDataObjects {
    if (native != self.nativeAd) return;
    NSLog(@"nativeDataAdLoadSuccess %@", nativeDataObjects.firstObject);
    OSETNativeDataAdObject *data = nativeDataObjects.firstObject;
    if (!data) {
        [self logFailure:@"请求成功但未返回素材"];
        return;
    }
    [self logSuccess:@"请求成功 %lu 条", (unsigned long)nativeDataObjects.count];
    self.adView = [self makeAdViewWithDataObject:data];
}

- (void)nativeDataAdFailedToLoad:(id)nativeDataAd error:(NSError *)error {
    if (nativeDataAd != self.nativeAd) return;
    NSLog(@"nativeDataAdFailedToLoad %@", error);
    [self logFailure:@"请求失败 %@", error.localizedDescription];
}

// MARK: OSETNativeAdRendererDelegate

- (void)OSETNativeAdRendererWillExpose:(OSETNativeAdRenderer *)renderer {
    NSLog(@"OSETNativeAdRendererWillExpose =%@", renderer.dataObject);
    [self logEvent:@"曝光"];
}

- (void)OSETNativeAdRendererDidClick:(OSETNativeAdRenderer *)renderer {
    NSLog(@"OSETNativeAdRendererDidClick =%@", renderer.dataObject);
    [self logEvent:@"点击"];
}

- (void)OSETNativeAdRendererDidClose:(OSETNativeAdRenderer *)renderer {
    NSLog(@"OSETNativeAdRendererDidClose =%@", renderer.dataObject);
    [self logInfo:@"关闭"];
    [self.nativeAdRender unregisterDataObject];
    self.adView = nil;
}

- (void)OSETNativeAdRendererDetailViewClosed:(OSETNativeAdRenderer *)renderer {
    NSLog(@"OSETNativeAdRendererDetailViewClosed =%@", renderer.dataObject);
    [self logInfo:@"关闭落地页"];
}

@end
