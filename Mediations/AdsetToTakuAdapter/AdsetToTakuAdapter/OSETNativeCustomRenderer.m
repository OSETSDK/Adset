//
//  OSETNativeCustomRenderer.m
//
//

#import "OSETNativeCustomRenderer.h"
#import "OSETNativeCustomEvent.h"
@interface OSETNativeCustomRenderer()
@property (nonatomic, strong) ATNativeAdRenderConfig *configuration;
/// 最新绑定或销毁使排队中的旧容器操作失效。
@property (atomic, strong) NSObject *bindingToken;
@end
@implementation OSETNativeCustomRenderer

#pragma mark - 推荐实现，释放资源
- (void)dealloc {
    OSETNativeAdRenderer *renderer = _renderer;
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

#pragma mark - 必须实现，获取配置并设置给自定义广告平台 SDK
- (void)setNativeADConfiguration:(ATNativeAdRenderConfig *)configuration {
    self.configuration = [configuration isKindOfClass:ATNativeAdRenderConfig.class] ? configuration : nil;
}

#pragma mark - 必须实现，根据渲染类型注册容器
- (void)registerClickableViews:(NSArray<UIView *> *)clickableViews withContainer:(UIView *)container registerArgument:(ATNativeRegisterArgument *)registerArgument {

    NSObject *token = [NSObject new];
    self.bindingToken = token;
    NSArray *views = [clickableViews isKindOfClass:NSArray.class] ? [clickableViews copy] : @[];
    __weak typeof(self) weakSelf = self;
    dispatch_block_t registerViews = ^{
        OSETNativeCustomRenderer *owner = weakSelf;
        if (owner.bindingToken != token) return;
        if (owner.nativeAdRenderType == ATNativeAdRenderExpress) {
            [owner templateRender];
        } else if ([container isKindOfClass:UIView.class]) {
            [owner registerSelfRenderedClickableViews:views withContainer:container registerArgument:registerArgument token:token];
        }
    };
    if (NSThread.isMainThread) registerViews();
    else dispatch_async(dispatch_get_main_queue(), registerViews);
}

- (void)destoryView {
    NSObject *token = [NSObject new];
    self.bindingToken = token;
    __weak typeof(self) weakSelf = self;
    dispatch_block_t destroy = ^{
        OSETNativeCustomRenderer *owner = weakSelf;
        if (owner.bindingToken == token) [owner destroyViewOnMain];
    };
    if (NSThread.isMainThread) destroy();
    else dispatch_async(dispatch_get_main_queue(), destroy);
}

- (void)destroyViewOnMain {
    [self.renderer unregisterDataObject];
    [super destoryView];
}

#pragma mark - 模板
- (void)templateRender {
    UIViewController *rootVC = self.configuration.rootViewController;
    if (rootVC == nil) {
        rootVC = [ATGeneralManage getCurrentViewControllerWithWindow:nil];
    }
    self.feedAdModel.viewController = rootVC;
}
#pragma mark - 自渲染
- (void)registerSelfRenderedClickableViews:(NSArray *)clickableViews
                             withContainer:(UIView *)container
                          registerArgument:(ATNativeRegisterArgument *)registerArgument
                                     token:(NSObject *)token {

    UIViewController *rootVC = self.configuration.rootViewController;
    if (rootVC == nil) {
        rootVC = [ATGeneralManage getCurrentViewControllerWithWindow:nil];
    }
    self.feedDataAdModel.viewController = rootVC;
    self.renderer.viewController = rootVC;
    OSETNativeDataAdObject *data = self.dataAdObject;
    if (!data) return;
    [self.renderer registerContainerView:container withDataObject:data];
    if (self.bindingToken != token || self.renderer.dataObject != data) return;
    UIView *mediaContainer = self.mediaView;
    UIView *media = self.renderer.mediaView;
    if (media && mediaContainer && mediaContainer != media && mediaContainer != container &&
        ![container isDescendantOfView:mediaContainer] && ![mediaContainer isDescendantOfView:media]) {
        if (![mediaContainer isDescendantOfView:container]) {
            if (CGRectIsEmpty(mediaContainer.frame)) {
                mediaContainer.frame = container.bounds;
            }
            [container insertSubview:mediaContainer atIndex:0];
        }
        media.frame = mediaContainer.bounds;
        media.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [mediaContainer addSubview:media];
    }
    NSMutableArray<UIView *> *validViews = [NSMutableArray array];
    for (id view in clickableViews) {
        if ([view isKindOfClass:UIView.class]) [validViews addObject:view];
    }
    [self.renderer registerClickableViews:validViews];
    if (self.bindingToken != token || self.renderer.dataObject != data) return;
    id closeView = [registerArgument isKindOfClass:ATNativeRegisterArgument.class] ? registerArgument.dislikeButton : nil;
    [self.renderer registerCloseView:[closeView isKindOfClass:UIView.class] ? closeView : nil];

}


@end
