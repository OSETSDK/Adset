//
//  OSETNativeAdViewCreator.m
//
//

#import "OSETNativeAdViewCreator.h"
#import "OSETToBidBiddingHelper.h"
#import <WindFoundation/WindFoundation.h>

@interface OSETNativeAdViewCreator()<OSETNativeAdRendererDelegate>
@property (nonatomic, strong) OSETBaseView *expressAdView;
@property (nonatomic, strong) OSETNativeAd *expressAd;
@property (nonatomic, strong) OSETNativeDataAd *expressDataAd;
/// 原始素材跨宿主容器解绑保留，再绑定时重新交给渲染器。
@property (nonatomic, strong) OSETNativeDataAdObject *dataObject;
@property (nonatomic, strong) OSETNativeAdRenderer *expressDataAdRender;
@property (nonatomic, strong) UIImage *image;
/// 最新绑定或解绑使排队中的旧容器操作失效。
@property (atomic, strong) NSObject *bindingToken;
@end
@implementation OSETNativeAdViewCreator

@synthesize adLogoView = _adLogoView;
@synthesize dislikeBtn = _dislikeBtn;
@synthesize imageView = _imageView;
@synthesize imageViewArray = _imageViewArray;
@synthesize mediaView = _mediaView;
//@synthesize interactiveView = _interactiveView;

- (instancetype)initWithExpressAd:(OSETNativeAd *)nativeAd adView:(OSETBaseView *)adView{
    self = [super init];
    if (self) {
        _expressAd  = nativeAd;
        _expressAdView = adView;
    }
    return self;
}
- (instancetype)initWithNativeDataAdAd:(OSETNativeDataAd *)nativeDataAd adData:(OSETNativeDataAdObject *)adData{
    self = [super init];
    if (self) {
        _expressDataAd  = nativeDataAd;
        _dataObject = adData;
        OSETNativeAdRenderer *expressDataAdRenderer = [OSETNativeAdRenderer new];
        expressDataAdRenderer.delegate = self;
        _expressDataAdRender = expressDataAdRenderer;
    }
    return self;
}
- (void)unregisterDataObject {
    NSObject *token = [NSObject new];
    self.bindingToken = token;
    __weak typeof(self) weakSelf = self;
    dispatch_block_t unregister = ^{
        OSETNativeAdViewCreator *owner = weakSelf;
        if (owner.bindingToken == token) [owner unregisterOnMain];
    };
    if (NSThread.isMainThread) unregister();
    else dispatch_async(dispatch_get_main_queue(), unregister);
}

- (void)unregisterOnMain {
    if (self.expressAdView && [self.delegate respondsToSelector:@selector(OSETNativeAdViewCreatorDidUnbindExpressAd:)]) {
        [self.delegate OSETNativeAdViewCreatorDidUnbindExpressAd:self];
    }
    [self.expressDataAdRender unregisterDataObject];
}
- (void)setRootViewController:(UIViewController *)viewController {
    if(self.expressAd){
        self.expressAd.viewController = viewController;
    }
    if(self.expressDataAd){
        self.expressDataAd.viewController = viewController;
    }
    if(self.expressDataAdRender){
        self.expressDataAdRender.viewController = viewController;
    }
}
- (void)refreshData {
    if (self.expressAdView && [self.delegate respondsToSelector:@selector(OSETNativeAdViewCreatorWillBindExpressAd:)]) {
        [self.delegate OSETNativeAdViewCreatorWillBindExpressAd:self];
    }
}

- (void)registerContainer:(UIView *)containerView withClickableViews:(NSArray<UIView *> *)clickableViews {
    if (![containerView isKindOfClass:UIView.class]) return;
    if (self.expressAdView) {
        [self refreshData];
        return;
    }
    NSObject *token = [NSObject new];
    self.bindingToken = token;
    NSArray *views = [clickableViews isKindOfClass:NSArray.class] ? [clickableViews copy] : @[];
    __weak typeof(self) weakSelf = self;
    dispatch_block_t registerViews = ^{
        OSETNativeAdViewCreator *owner = weakSelf;
        if (owner.bindingToken == token) [owner registerOnMainWithContainer:containerView clickableViews:views token:token];
    };
    if (NSThread.isMainThread) registerViews();
    else dispatch_async(dispatch_get_main_queue(), registerViews);
}

- (void)registerOnMainWithContainer:(UIView *)containerView clickableViews:(NSArray *)clickableViews token:(NSObject *)token {
    OSETNativeDataAdObject *data = self.dataObject;
    if (!data) return;
    [self.expressDataAdRender registerContainerView:containerView withDataObject:data];
    if (self.bindingToken != token || self.expressDataAdRender.dataObject != data) return;
    UIView *host = self.mediaView;
    UIView *player = self.expressDataAdRender.mediaView;
    if (host && player && player != host && host != containerView &&
        ![containerView isDescendantOfView:host] && ![host isDescendantOfView:player]) {
        if (![host isDescendantOfView:containerView]) {
            if (CGRectIsEmpty(host.frame)) {
                host.frame = containerView.bounds;
                host.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
            }
            [containerView insertSubview:host atIndex:0];
        }
        player.frame = host.bounds;
        player.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [host addSubview:player];
    }
    NSMutableArray<UIView *> *validViews = [NSMutableArray array];
    for (id view in clickableViews) {
        if ([view isKindOfClass:UIView.class]) [validViews addObject:view];
    }
    [self.expressDataAdRender registerClickableViews:validViews];
    if (self.bindingToken != token || self.expressDataAdRender.dataObject != data) return;
    [self.expressDataAdRender registerCloseView:self.dislikeBtn];
}
- (void)setPlaceholderImage:(UIImage *)placeholderImage {
    _image = placeholderImage;
}
#pragma mark - Getter
- (UIView *)adLogoView {
    if (!_adLogoView) {
        UIImage *mark = [self.dataObject respondsToSelector:@selector(adMarkImage)] ? self.dataObject.adMarkImage : nil;
        NSString *address = self.dataObject.adIconUrl;
        NSURL *url = !mark && [address isKindOfClass:NSString.class] && address.length ? [NSURL URLWithString:address] : nil;
        if (!mark && !url) return nil;
        UIImageView *logo = [[UIImageView alloc] initWithImage:mark];
        logo.contentMode = UIViewContentModeScaleAspectFit;
        if (url) [logo sm_setImageWithURL:url];
        // 完整标识在下载前就提供确定的容器，宿主无需根据异步图片的宽高猜测是否带字。
        if (mark || [url.lastPathComponent isEqualToString:@"qidian_text_logo.png"]) {
            UIView *badge = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 42, 18)];
            badge.userInteractionEnabled = NO;
            logo.frame = badge.bounds;
            logo.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
            [badge addSubview:logo];
            _adLogoView = badge;
        } else {
            _adLogoView = logo;
        }
    }
    return _adLogoView;
}
- (UIButton *)dislikeBtn {
    if (!_dislikeBtn) {
        _dislikeBtn = [[UIButton alloc]init];
//        [_dislikeBtn setTitle:@"X" forState:UIControlStateNormal];
    }
    return  _dislikeBtn;
}
- (UIImageView *)imageView {
    if (!_imageView) {
        _imageView = [[UIImageView alloc] init];
        _imageView.contentMode = UIViewContentModeScaleAspectFit;
        NSURL *imageURL = OSETToBidNativeImageURL(self.dataObject);
        _imageView.image = self.image;
        if (imageURL) {
            [_imageView sm_setImageWithURL:imageURL placeholderImage:self.image];
        }
    }
    return _imageView;
}
- (NSArray<UIImageView *> *)imageViewArray {
    return @[];
}
- (UIView *)mediaView {
    if (!self.dataObject.isVideoAd) return nil;
    // ToBid先取媒体容器做布局，奇点在登记广告后才创建播放器。
    if (!_mediaView) {
        _mediaView = [UIView new];
        _mediaView.clipsToBounds = YES;
    }
    return _mediaView;
}
- (UIView *)interactiveView {
    if(self.dataObject.isShake){
        if(self.expressDataAdRender.shakeView){
            return  self.expressDataAdRender.shakeView;
        }else{
            return [UIView new];
        }
    }else{
        return [UIView new];
    }
}
/**
 广告曝光回调
 */
- (void)OSETNativeAdRendererWillExpose:(OSETNativeAdRenderer *)renderer{
    if ([self.delegate respondsToSelector:@selector(OSETNativeAdViewCreatorWillExpose:)]) {
        [self.delegate OSETNativeAdViewCreatorWillExpose:renderer];
    }
}

/**
 广告点击回调
 */
- (void)OSETNativeAdRendererDidClick:(OSETNativeAdRenderer *)renderer{
    if ([self.delegate respondsToSelector:@selector(OSETNativeAdViewCreatorDidClick:)]) {
        [self.delegate OSETNativeAdViewCreatorDidClick:renderer];
    }

}
/**
 广告关闭回调
 */
- (void)OSETNativeAdRendererDidClose:(OSETNativeAdRenderer *)renderer{
    if ([self.delegate respondsToSelector:@selector(OSETNativeAdViewCreatorDidClose:)]) {
        [self.delegate OSETNativeAdViewCreatorDidClose:renderer];
    }
}
/**
 广告详情页关闭回调
 */
- (void)OSETNativeAdRendererDetailViewClosed:(OSETNativeAdRenderer *)renderer{
    if ([self.delegate respondsToSelector:@selector(OSETNativeAdViewCreatorDetailViewClosed:)]) {
        [self.delegate OSETNativeAdViewCreatorDetailViewClosed:renderer];
    }
}
- (void)dealloc {
    OSETNativeAdRenderer *renderer = _expressDataAdRender;
    if (!renderer) return;
    if (NSThread.isMainThread) {
        renderer.delegate = nil;
        [renderer unregisterDataObject];
    } else {
        dispatch_async(dispatch_get_main_queue(), ^{
            renderer.delegate = nil;
            [renderer unregisterDataObject];
        });
    }
}

@end
