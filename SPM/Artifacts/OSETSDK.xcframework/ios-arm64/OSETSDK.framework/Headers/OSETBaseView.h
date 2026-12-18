//
//  OSETBaseView.h
//  YhsADSProject
//
//  Created by Shens on 7/11/2024.
//

#import <UIKit/UIKit.h>
#import <OSETSDK/OSETBaseAd.h>

NS_ASSUME_NONNULL_BEGIN

/** 广告展示容器；由加载结果交付，宿主持有期间可查询报价及回传竞价结果。 */
@interface OSETBaseView : UIView

/// 广告 eCPM，单位分，初始值为 -1。
@property(nonatomic,readonly,assign)NSInteger eCPM;

/// Banner 渠道返回的视图原始尺寸，单位为点；尺寸未知或其他广告格式返回 CGSizeZero。最终展示尺寸可读 bounds.size。
@property (nonatomic, assign, readonly) CGSize originalAdViewSize;

/**
 * 外部聚合向本广告回传竞胜；同一广告同方向的重复回传只处理一次，不触发宿主竞价结果回调。
 * @param info 公开竞价字段常量对应的字典，可通过secondPrice提供二价。
 * @note 在主线程、广告加载完成后对实际返回的展示容器调用；未关联广告时忽略。
 */
- (void)reportBiddingWinWithInfo:(nullable NSDictionary *)info;
/**
 * 外部聚合向本广告回传竞败；保留胜者渠道、价格和失败原因，并转交支持通知的广告源。
 * @param info lossReason使用文档协议码1～5，缺失或无效时归Other=5；扩展字段按OSETBiddingInfoExtraKey约定处理。
 * @note 在主线程、广告加载完成后对实际返回的展示容器调用；未关联广告时忽略。同一广告同方向的重复回传只处理一次。
 */
- (void)reportBiddingLossWithInfo:(nullable NSDictionary *)info;

@end

NS_ASSUME_NONNULL_END
