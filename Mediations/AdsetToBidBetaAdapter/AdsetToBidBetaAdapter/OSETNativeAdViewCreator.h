//
//  OSETNativeAdViewCreator.h
//
//

#import <Foundation/Foundation.h>
#import <WindMillSDK/WindMillSDK.h>

#import <OSETSDK/OSETSDK.h>

@class OSETNativeAdViewCreator;

@protocol OSETNativeAdViewCreatorDelegate <NSObject>

@optional
/** ToBid已请求绑定本份模板；在当前绑定调用返回后交付待处理结果。 */
- (void)OSETNativeAdViewCreatorWillBindExpressAd:(OSETNativeAdViewCreator * _Nonnull)creator;
/** 模板已解除宿主绑定。 */
- (void)OSETNativeAdViewCreatorDidUnbindExpressAd:(OSETNativeAdViewCreator * _Nonnull)creator;

/**
 广告曝光回调
 */
- (void)OSETNativeAdViewCreatorWillExpose:(OSETNativeAdRenderer * _Nonnull)renderer;

/**
 广告点击回调
 */
- (void)OSETNativeAdViewCreatorDidClick:(OSETNativeAdRenderer * _Nonnull)renderer;

/**
 广告关闭回调
 */
- (void)OSETNativeAdViewCreatorDidClose:(OSETNativeAdRenderer * _Nonnull)renderer;

/**
 广告详情页关闭回调
 */
- (void)OSETNativeAdViewCreatorDetailViewClosed:(OSETNativeAdRenderer * _Nonnull)renderer;

@end
NS_ASSUME_NONNULL_BEGIN
@interface OSETNativeAdViewCreator : NSObject<AWMMediatedNativeAdViewCreator>

@property (nonatomic, weak) id<OSETNativeAdViewCreatorDelegate> delegate;

- (instancetype)initWithExpressAd:(OSETNativeAd *)nativeAd adView:(OSETBaseView *)adView;
- (instancetype)initWithNativeDataAdAd:(OSETNativeDataAd *)nativeDataAd adData:(OSETNativeDataAdObject *)adData;
-(void)unregisterDataObject;
@end

NS_ASSUME_NONNULL_END
