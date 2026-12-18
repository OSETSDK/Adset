//
//  OSETBaseAd.h
//  YhsADSProject
//
//  Created by Shens on 11/11/2024.
//

#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <OSETSDK/OSETAdConfig.h>

NS_ASSUME_NONNULL_BEGIN

/** 聚合广告基类，保存公共尺寸与竞价参数；宿主应持有具体格式实例至加载及展示结束。 */
@interface OSETBaseAd : NSObject
/// 本次请求的广告尺寸，单位pt，默认CGSizeZero；加载前设置，不影响展示尺寸的回退规则。
@property (nonatomic, assign) CGSize adSize;

/// 加载超时时间，单位秒。加载前设置，正数覆盖本轮广告位配置，包含等待配置和交付首个视图的时间。
/// 默认 0，非正数或非有限值沿用服务端配置，配置缺失时为 3.5 秒。加载中修改仅影响下次请求。
@property (nonatomic, assign) NSTimeInterval timeoutInterval;

/**
 * 向当前广告回传外部竞价胜出结果。
 * @param info 旧公开竞价字段常量对应的字典，可通过secondPrice提供二价。
 * @note 在主线程、广告加载完成后调用；没有已加载广告时忽略。调用不代表远端已接收。
 */
- (void)reportBiddingWinWithInfo:(nullable NSDictionary *)info;
/**
 * 向当前广告回传外部竞价失败结果及胜者信息。
 * @param info lossReason使用文档协议码1～5，缺失或无效时归Other=5；扩展字段按OSETBiddingInfoExtraKey约定处理。
 * @note 在主线程、广告加载完成后调用；模板多视图场景应对具体OSETBaseView回传。
 */
- (void)reportBiddingLossWithInfo:(nullable NSDictionary *)info;

@end

NS_ASSUME_NONNULL_END
