#import "AdExampleViewController.h"
#import <OSETSDK/OSETSDK.h>

@interface NativeViewController () <OSETNativeDataAdDelegate, OSETNativeAdRendererDelegate>
@property (nonatomic, strong) OSETNativeDataAd *ad;
@property (nonatomic, strong) OSETNativeAdRenderer *renderer;
@end

@implementation NativeViewController

+ (NSString *)formatName { return @"自渲染信息流"; }

- (CGSize)cardSize {
    CGFloat width = self.adContainer.bounds.size.width;
    return CGSizeMake(width, round(width * 9 / 16) + 68);
}

- (void)loadAdWithSlotID:(NSString *)slotID {
    [self clearNativeAd];
    self.ad = [[OSETNativeDataAd alloc] initWithSlotId:slotID size:self.cardSize rootViewController:self];
    self.ad.delegate = self;
    [self.ad loadAdData];
}

- (void)nativeDataAdLoadSuccessWithNative:(id)ad nativeDataObjects:(NSArray<OSETNativeDataAdObject *> *)objects {
    if (ad != self.ad) return;
    OSETNativeDataAdObject *data = objects.firstObject;
    if (!data.isAdValid) {
        [self clearNativeAd];
        [self finishWithMessage:@"素材已失效，请重新加载"];
        return;
    }
    if (data.isVideoAd) {
        [self renderData:data image:nil];
        return;
    }

    // 图片准备好后再挂载广告，避免出现空白曝光。
    id first = data.imageList.firstObject;
    NSString *url = [first isKindOfClass:NSDictionary.class] ? first[@"url"] : nil;
    if (![url isKindOfClass:NSString.class] || !url.length) url = data.coverUrl;
    __weak typeof(self) weakSelf = self;
    [self loadImage:url completion:^(UIImage *image) {
        if (ad != weakSelf.ad) return;
        if (image && data.isAdValid) {
            [weakSelf renderData:data image:image];
        } else {
            [weakSelf clearNativeAd];
            [weakSelf finishWithMessage:@"图片不可用，请重新加载"];
        }
    }];
}

/** 宿主负责布局，SDK 负责广告交互、视频和曝光。 */
- (void)renderData:(OSETNativeDataAdObject *)data image:(UIImage *)image {
    CGSize size = self.cardSize;
    UIView *card = [[UIView alloc] initWithFrame:(CGRect){CGPointZero, size}];
    CGFloat mediaHeight = size.height - 68;
    OSETNativeAdRenderer *renderer = [[OSETNativeAdRenderer alloc] init];
    self.renderer = renderer;
    renderer.viewController = self;
    renderer.delegate = self;
    [renderer registerContainerView:card withDataObject:data];
    if (renderer != self.renderer) return;

    UIView *media = data.isVideoAd ? renderer.mediaView : [[UIImageView alloc] initWithImage:image];
    if (!media) {
        [self clearNativeAd];
        [self finishWithMessage:@"未获取到媒体视图"];
        return;
    }
    media.frame = CGRectMake(0, 0, size.width, mediaHeight);
    media.contentMode = UIViewContentModeScaleAspectFit;
    media.clipsToBounds = YES;
    [card addSubview:media];
    UIView *prompt = renderer.shakeView;
    if (prompt) {
        prompt.frame = CGRectMake(20, mediaHeight - 78, size.width - 40, 44);
        prompt.backgroundColor = [UIColor colorWithWhite:0 alpha:0.5];
        prompt.userInteractionEnabled = NO;
        [card addSubview:prompt];
    }

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(0, mediaHeight + 6, size.width - 110, 56)];
    title.text = data.title.length ? data.title : data.appName;
    title.font = [UIFont boldSystemFontOfSize:16];
    title.numberOfLines = 2;
    [card addSubview:title];

    UIButton *action = [UIButton buttonWithType:UIButtonTypeSystem];
    action.frame = CGRectMake(size.width - 104, mediaHeight + 12, 104, 44);
    [action setTitle:data.buttonText.length ? data.buttonText : @"查看详情" forState:UIControlStateNormal];
    [card addSubview:action];

    UIButton *close = [UIButton buttonWithType:UIButtonTypeSystem];
    close.frame = CGRectMake(size.width - 44, 0, 44, 44);
    [close setImage:[UIImage systemImageNamed:@"xmark.circle.fill"] forState:UIControlStateNormal];
    close.tintColor = UIColor.whiteColor;
    close.backgroundColor = [UIColor colorWithWhite:0 alpha:0.45];
    close.accessibilityLabel = @"关闭广告";
    [card addSubview:close];
    [self addAdMark:data toCard:card mediaHeight:mediaHeight];

    // 素材可能在注册期间过期。失败回调会同步解绑，不能再挂载旧卡片。
    [renderer registerClickableViews:@[media, title, action] creativeViews:@[action]];
    if (renderer != self.renderer) return;
    [renderer registerCloseView:close];
    if (renderer != self.renderer) return;
    [self finishWithMessage:@"自渲染广告已加载"];
    [self displayView:card];
}

- (void)addAdMark:(OSETNativeDataAdObject *)data toCard:(UIView *)card mediaHeight:(CGFloat)height {
    UILabel *badge = [[UILabel alloc] initWithFrame:CGRectMake(6, height - 26, 48, 20)];
    badge.text = @"广告";
    badge.font = [UIFont systemFontOfSize:11];
    badge.textAlignment = NSTextAlignmentCenter;
    badge.textColor = UIColor.whiteColor;
    badge.backgroundColor = [UIColor colorWithWhite:0 alpha:0.55];
    [card addSubview:badge];

    UIImageView *icon = [[UIImageView alloc] initWithFrame:badge.bounds];
    icon.contentMode = UIViewContentModeScaleAspectFit;
    [badge addSubview:icon];
    if (data.adMarkImage) {
        badge.text = nil;
        icon.image = data.adMarkImage;
    } else if (data.adIconUrl.length) {
        [self loadImage:data.adIconUrl completion:^(UIImage *image) {
            if (!image) return;
            if ([[NSURL URLWithString:data.adIconUrl].lastPathComponent isEqualToString:@"qidian_text_logo.png"]) {
                badge.text = nil;
            } else {
                badge.textAlignment = NSTextAlignmentRight;
                icon.frame = CGRectMake(2, 2, 18, 16);
            }
            icon.image = image;
        }];
    }
}

- (void)loadImage:(NSString *)address completion:(void (^)(UIImage *))completion {
    NSURL *url = address.length ? [NSURL URLWithString:address] : nil;
    if (!url.host.length || ![@[@"https", @"http"] containsObject:url.scheme.lowercaseString]) {
        completion(nil);
        return;
    }
    NSURLRequest *request = [NSURLRequest requestWithURL:url cachePolicy:NSURLRequestUseProtocolCachePolicy timeoutInterval:15];
    NSURLSessionDataTask *task = [NSURLSession.sharedSession dataTaskWithRequest:request
        completionHandler:^(NSData *bytes, NSURLResponse *response, NSError *error) {
            NSInteger status = [(NSHTTPURLResponse *)response statusCode];
            UIImage *image = !error && status == 200 && bytes.length ? [UIImage imageWithData:bytes] : nil;
            dispatch_async(dispatch_get_main_queue(), ^{ completion(image); });
        }];
    [task resume];
}

- (void)nativeDataAdFailedToLoad:(id)ad error:(NSError *)error {
    if (ad != self.ad) return;
    [self clearNativeAd];
    [self finishWithMessage:error.localizedDescription];
}

- (void)OSETNativeAdRendererWillExpose:(OSETNativeAdRenderer *)renderer {
    if (renderer == self.renderer) self.statusLabel.text = @"自渲染广告已展示";
}

- (void)OSETNativeAdRendererDidClose:(OSETNativeAdRenderer *)renderer {
    if (renderer != self.renderer) return;
    [self clearNativeAd];
    [self finishWithMessage:@"自渲染广告已关闭"];
}

- (void)OSETNativeAdRenderer:(OSETNativeAdRenderer *)renderer didFailToRenderWithError:(NSError *)error {
    if (renderer != self.renderer) return;
    [self clearNativeAd];
    [self finishWithMessage:error.localizedDescription];
}

- (void)clearNativeAd {
    self.renderer.delegate = nil;
    [self.renderer unregisterDataObject];
    self.renderer = nil;
    self.ad = nil;
    [self removeAdView];
}

- (void)dealloc {
    [_renderer unregisterDataObject];
}

@end
