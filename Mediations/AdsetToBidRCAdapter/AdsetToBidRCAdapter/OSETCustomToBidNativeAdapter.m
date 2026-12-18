//
//  OSETCustomToBidNativeAdapter.m
//
//

#import "OSETCustomToBidNativeAdapter.h"

#import "OSETNativeAdViewCreator.h"
#import <WindFoundation/WindFoundation.h>
#import "OSETCustomToBidNativeAdData.h"
#import <OSETSDK/OSETSDK.h>
#import "OSETToBidBiddingHelper.h"
@interface OSETCustomToBidNativeAdapter ()<OSETNativeAdDelegate,OSETNativeDataAdDelegate,OSETNativeAdViewCreatorDelegate>
@property (nonatomic, weak) id<AWMCustomNativeAdapterBridge> bridge;
@property (atomic,strong) OSETNativeAd *nativeAd;
@property (atomic,strong) OSETNativeDataAd *nativeDataAd;
@property (atomic, strong) id biddingAd;
@property (nonatomic, assign) BOOL isExpressAd;
@property (nonatomic, assign) BOOL loaded;
@property (nonatomic, strong) OSETNativeDataAdObject *loadedData;
/// 当前模板的宿主绑定入口。
@property (nonatomic, strong) OSETNativeAdViewCreator *expressCreator;
/// 当前模板已完成一次ToBid绑定调用。
@property (nonatomic, assign) BOOL expressBound;
/// 厂商真实渲染成功尚待交付。
@property (nonatomic, assign) BOOL expressRenderPending;
/// 当前模板已交付过渲染结果。
@property (nonatomic, assign) BOOL expressRenderDelivered;
/// 最近交付的模板尺寸，尺寸更新仍需通知。
@property (nonatomic, assign) CGSize expressDeliveredSize;
/// 绑定、解绑和加载切换时使排队交付失效。
@property (nonatomic, assign) NSUInteger expressBindingGeneration;

/// 当前加载或销毁操作的标记，跨线程交给主队列前检查。
@property (atomic, strong) NSObject *operationToken;
/// 创建当前广告时的操作标记，后台取消后立即阻止旧结果。
@property (atomic, strong) NSObject *nativeOperationToken;
/// 当前模板暂时解除宿主绑定，素材身份仍可用于重绑。
@property (nonatomic, assign) BOOL expressUnbound;


@end

@implementation OSETCustomToBidNativeAdapter
- (instancetype)initWithBridge:(id<AWMCustomNativeAdapterBridge>)bridge {
    self = [super init];
    if (self) {
        _bridge = bridge;
    }
    return self;
}

- (void)loadAdWithPlacementId:(NSString *)placementId adSize:(CGSize)size parameter:(AWMParameter *)parameter {
    NSObject *token = [NSObject new];
    self.operationToken = token;
    if (!NSThread.isMainThread) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (self.operationToken == token) [self loadAdOnMainWithSize:size parameter:parameter operationToken:token];
        });
        return;
    }
    if (self.operationToken == token) [self loadAdOnMainWithSize:size parameter:parameter operationToken:token];
}

- (void)loadAdOnMainWithSize:(CGSize)size parameter:(AWMParameter *)parameter operationToken:(NSObject *)token {
    if (self.operationToken != token) return;
    [self clearLoadedAd];
    self.nativeOperationToken = token;
    NSString *slotId = OSETToBidSlotID(parameter);
    if (!slotId) {
        NSError *error = [NSError errorWithDomain:@"OSETToBidAdapter" code:-1
                                         userInfo:@{NSLocalizedDescriptionKey: @"信息流广告位缺失"}];
        [self.bridge nativeAd:self didLoadFailWithError:error];
        return;
    }
    NSDictionary *customInfo = [parameter.customInfo isKindOfClass:NSDictionary.class] ? parameter.customInfo : nil;
    id express = customInfo[@"isExpressAd"];
    self.isExpressAd = [express respondsToSelector:@selector(boolValue)] && [express boolValue];
    UIViewController *viewController = OSETToBidForegroundWindow().rootViewController;
    // 每轮使用本次 slot、尺寸及宿主，旧对象与回调在上面解除。
    if (self.isExpressAd) {
        self.nativeAd = [[OSETNativeAd alloc] initWithSlotId:slotId size:size rootViewController:viewController];
        self.nativeAd.delegate = self;
        [self.nativeAd loadAdData];
    } else {
        self.nativeDataAd = [[OSETNativeDataAd alloc] initWithSlotId:slotId size:size rootViewController:viewController];
        self.nativeDataAd.delegate = self;
        [self.nativeDataAd loadAdData];
    }
}

- (BOOL)isCurrentNativeOperation {
    return self.nativeOperationToken && self.nativeOperationToken == self.operationToken;
}

- (BOOL)mediatedAdStatus {
    return self.isCurrentNativeOperation && self.loaded && self.biddingAd && (!self.loadedData || self.loadedData.isAdValid);
}

- (void)didReceiveBidResult:(AWMMediaBidResult *)result {
    NSObject *operation = self.nativeOperationToken;
    id ad = self.biddingAd;
    if (operation && operation == self.operationToken) OSETToBidReportBidResult(ad, result);
}

- (void)destory {
    NSObject *token = [NSObject new];
    self.operationToken = token;
    if (!NSThread.isMainThread) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (self.operationToken == token) [self clearLoadedAd];
        });
        return;
    }
    if (self.operationToken == token) [self clearLoadedAd];
}

- (void)clearLoadedAd {
    [self clearExpressRenderHandoff];
    self.nativeOperationToken = nil;
    self.loaded = NO;
    self.loadedData = nil;
    self.nativeAd.delegate = nil;
    self.nativeDataAd.delegate = nil;
    self.nativeAd = nil;
    self.nativeDataAd = nil;
    self.biddingAd = nil;
}

/// 信息流加载成功
- (void)nativeDataAdLoadSuccessWithNative:(id)nativeDataAd nativeDataObjects:(NSArray<OSETNativeDataAdObject *> * _Nullable)nativeDataObjects{
    OSETNativeDataAd *loadedAd = self.nativeDataAd;
    if (!self.isCurrentNativeOperation || self.isExpressAd || nativeDataAd != loadedAd || !loadedAd) {
        return;
    }
    OSETNativeDataAdObject *adData = [nativeDataObjects isKindOfClass:[NSArray class]]
        ? nativeDataObjects.firstObject : nil;
    if (![adData isKindOfClass:[OSETNativeDataAdObject class]]) {
        [self.bridge nativeAd:self didLoadFailWithError:[NSError errorWithDomain:@"OSETToBidAdapter"
            code:-1 userInfo:@{NSLocalizedDescriptionKey: @"OSET 自渲染信息流返回空广告"}]];
        return;
    }
    self.loaded = YES;
    self.loadedData = adData;
    self.biddingAd = loadedAd;
    NSString *price = [NSString stringWithFormat:@"%ld",(long)adData.eCPM];
    [self.bridge nativeAd:self didAdServerResponseWithExt:@{
        WindMillConstant.ECPM : price
    }];
    if (!self.isCurrentNativeOperation || self.biddingAd != loadedAd) {
        return;
    }
    NSMutableArray *adArray = [[NSMutableArray alloc] init];
    OSETNativeAdViewCreator * creator = [[OSETNativeAdViewCreator alloc] initWithNativeDataAdAd:loadedAd adData:adData];
    AWMMediatedNativeAd *mNativeAd = [[AWMMediatedNativeAd alloc] initWithData:[[OSETCustomToBidNativeAdData alloc]initWithAd:adData] viewCreator:creator originAd:adData];
    creator.delegate = self;
    [adArray addObject:mNativeAd];
    [self.bridge nativeAd:self didLoadWithNativeAds:adArray];
}
/// 加载失败
/// @param nativeDataAd 信息流实例
/// @param error 错误信息
- (void)nativeDataAdFailedToLoad:(id)nativeDataAd error:(NSError *)error{
    if (!self.isCurrentNativeOperation || nativeDataAd != self.nativeDataAd) return;
    self.loaded = NO;
    [self.bridge nativeAd:self didLoadFailWithError:error];
}

- (void)nativeExpressAdLoadSuccessWithNative:(id)native nativeExpressViews:(NSArray *)nativeExpressViews{
    OSETNativeAd *loadedAd = self.nativeAd;
    if (!self.isCurrentNativeOperation || !self.isExpressAd || native != loadedAd || !loadedAd) {
        return;
    }
    OSETBaseView *adView = [nativeExpressViews isKindOfClass:[NSArray class]]
        ? nativeExpressViews.firstObject : nil;
    if (![adView isKindOfClass:[OSETBaseView class]]) {
        [self.bridge nativeAd:self didLoadFailWithError:[NSError errorWithDomain:@"OSETToBidAdapter"
            code:-1 userInfo:@{NSLocalizedDescriptionKey: @"OSET 模板信息流返回空广告或无效 View"}]];
        return;
    }
    [self clearExpressRenderHandoff];
    OSETNativeAdViewCreator *creator = [[OSETNativeAdViewCreator alloc] initWithExpressAd:loadedAd adView:adView];
    creator.delegate = self;
    self.expressCreator = creator;
    // bridge 可能同步触发竞价结果，先保存当前广告 View。
    self.loaded = YES;
    self.biddingAd = adView;
    NSString *price = [NSString stringWithFormat:@"%ld",(long)adView.eCPM];
    [self.bridge nativeAd:self didAdServerResponseWithExt:@{
        WindMillConstant.ECPM : price
    }];
    if (!self.isCurrentNativeOperation || self.biddingAd != adView) {
        return;
    }
    NSMutableArray *adArray = [[NSMutableArray alloc] init];
    loadedAd.delegate = self;
    // 按 ToBid 官方示例明确回传模板类型，避免按普通图片处理。
    OSETCustomToBidNativeAdData *data = [OSETCustomToBidNativeAdData new];
    data.adMode = AWMMediatedNativeAdModeNativeExpress;
    data.adType = AWMNativeAdSlotAdTypeFeed;
    AWMMediatedNativeAd *mNativeAd = [[AWMMediatedNativeAd alloc] initWithData:data viewCreator:creator originAd:adView];
    mNativeAd.view = adView;
    [adArray addObject:mNativeAd];
    [self.bridge nativeAd:self didLoadWithNativeAds:adArray];
}

- (void)nativeExpressAdRenderSuccess:(id)nativeExpressView{
    if (!self.isCurrentNativeOperation || !self.isExpressAd || nativeExpressView != self.biddingAd || !self.loaded ||
        !self.expressCreator || ![nativeExpressView isKindOfClass:UIView.class]) return;
    self.expressRenderPending = YES;
    [self deliverPendingExpressRender];
}

/** 清除旧模板的交接状态，旧绑定调用排队的结果随之失效。 */
- (void)clearExpressRenderHandoff {
    self.expressBindingGeneration++;
    self.expressCreator.delegate = nil;
    self.expressCreator = nil;
    self.expressBound = NO;
    self.expressUnbound = NO;
    self.expressRenderPending = NO;
    self.expressRenderDelivered = NO;
    self.expressDeliveredSize = CGSizeZero;
}

/** 只交付厂商已经报告的结果；同尺寸重复结果不重复通知。 */
- (void)deliverPendingExpressRender {
    if (!self.isCurrentNativeOperation || !self.loaded || !self.expressBound || !self.expressRenderPending || !self.expressCreator) return;
    UIView *view = [self.biddingAd isKindOfClass:UIView.class] ? self.biddingAd : nil;
    if (!view) return;
    CGSize size = view.bounds.size;
    self.expressRenderPending = NO;
    if (self.expressRenderDelivered && CGSizeEqualToSize(size, self.expressDeliveredSize)) return;
    self.expressRenderDelivered = YES;
    self.expressDeliveredSize = size;
    [self.bridge nativeAd:self renderSuccessWithExpressView:view];
}

- (void)OSETNativeAdViewCreatorWillBindExpressAd:(OSETNativeAdViewCreator *)creator {
    if (!self.isCurrentNativeOperation || creator != self.expressCreator || !self.loaded) return;
    self.expressUnbound = NO;
    NSUInteger generation = self.expressBindingGeneration;
    NSObject *operation = self.nativeOperationToken;
    __weak typeof(self) weakSelf = self;
    __weak OSETNativeAdViewCreator *weakCreator = creator;
    // refreshData在ToBid绑定栈内调用；等其返回后再转交已到达的渲染结果。
    dispatch_async(dispatch_get_main_queue(), ^{
        OSETCustomToBidNativeAdapter *owner = weakSelf;
        if (!owner || !owner.loaded || !weakCreator || weakCreator != owner.expressCreator ||
            generation != owner.expressBindingGeneration || operation != owner.operationToken ||
            operation != owner.nativeOperationToken) return;
        owner.expressBound = YES;
        [owner deliverPendingExpressRender];
    });
}

- (void)OSETNativeAdViewCreatorDidUnbindExpressAd:(OSETNativeAdViewCreator *)creator {
    if (!self.isCurrentNativeOperation || creator != self.expressCreator) return;
    // 宿主View可重用；只使旧绑定的排队任务失效，保留同一素材的真实渲染结果。
    self.expressBindingGeneration++;
    self.expressBound = NO;
    self.expressUnbound = YES;
}

- (void)nativeExpressAdFailedToLoad:(nonnull id)nativeExpressAd error:(nonnull NSError *)error {
    if (!self.isCurrentNativeOperation || nativeExpressAd != self.nativeAd) return;
    [self clearExpressRenderHandoff];
    self.loaded = NO;
    [self.bridge nativeAd:self didLoadFailWithError:error];

}
- (void)nativeExpressAdFailedToRender:(nonnull id)nativeExpressView {
    if (!self.isCurrentNativeOperation || nativeExpressView != self.biddingAd) return;
    [self clearExpressRenderHandoff];
    self.loaded = NO;
    [self.bridge nativeAd:self renderFailWithExpressView:nativeExpressView andError:[NSError errorWithDomain:@"OSETToBidAdapter" code:-1 userInfo:@{NSLocalizedDescriptionKey:@"模板信息流渲染失败"}]];

}
- (void)nativeExpressAdDidClick:(nonnull id)nativeExpressView {
    if (!self.isCurrentNativeOperation || self.expressUnbound || nativeExpressView != self.biddingAd || !self.loaded) return;
    [self.bridge nativeAd:self didClickWithMediatedNativeAd:nativeExpressView];

}
- (void)nativeExpressAdDidClose:(nonnull id)nativeExpressView {
    if (!self.isCurrentNativeOperation || nativeExpressView != self.biddingAd) return;
    [self clearExpressRenderHandoff];
    self.loaded = NO;
    [self.bridge nativeAd:self didClose:nativeExpressView closeReasons:@[]];
}

- (void)nativeExpressAdDidExposured:(id)nativeExpressView{
    if (!self.isCurrentNativeOperation || self.expressUnbound || nativeExpressView != self.biddingAd || !self.loaded) return;
    [self.bridge nativeAd:self didVisibleWithMediatedNativeAd:nativeExpressView];
}
/**
 广告曝光回调
 */
- (void)OSETNativeAdViewCreatorWillExpose:(OSETNativeAdRenderer *)renderer{
    if (!self.isCurrentNativeOperation || renderer.dataObject != self.loadedData || !self.loaded) return;
    [self.bridge nativeAd:self didVisibleWithMediatedNativeAd:renderer.dataObject];
}
/**
 广告点击回调
 */
- (void)OSETNativeAdViewCreatorDidClick:(OSETNativeAdRenderer *)renderer{
    if (!self.isCurrentNativeOperation || renderer.dataObject != self.loadedData || !self.loaded) return;
    [self.bridge nativeAd:self didClickWithMediatedNativeAd:renderer.dataObject];
}

/**
 广告关闭回调
 */
- (void)OSETNativeAdViewCreatorDidClose:(OSETNativeAdRenderer *)renderer{
    if (!self.isCurrentNativeOperation || renderer.dataObject != self.loadedData || !self.loaded) return;
    self.loaded = NO;
    [self.bridge nativeAd:self didClose:renderer.dataObject closeReasons:@[]];
}

/**
 广告详情页关闭回调
 */
- (void)OSETNativeAdViewCreatorDetailViewClosed:(OSETNativeAdRenderer *)renderer{

}
@end
