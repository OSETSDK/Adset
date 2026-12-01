//
//  OSETRewardVideoAd.h
//  YhsADSProject
//
//  Created by 熊俊 on 2020/4/27.
//  Copyright © 2020 熊俊. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <Adset/OSETBaseAd.h>
NS_ASSUME_NONNULL_BEGIN
@class OSETRewardVideoAd;

/** 激励奖励类型；0为初始值，1为正常奖，3为渠道兜底奖；未知渠道整数原样保留。 */
typedef NS_ENUM(NSInteger, OSETRewardType) {
    OSETRewardTypeNone = 0,
    OSETRewardTypeNormal = 1,
    OSETRewardTypeFallback = 3
};

/** 激励广告加载、播放、奖励及交互事件；由广告实例弱引用代理。 */
@protocol OSETRewardVideoAdDelegate <NSObject>
@optional

/**
 * 通知激励素材加载成功。
 *
 * @param rewardVideoAd 当前激励广告实例。
 * @param slotId 宿主聚合广告位ID。
 * @note 加载成功后可直接调用展示接口；视频在内部预下载。
 */
- (void)rewardVideoDidReceiveSuccess:(OSETRewardVideoAd *)rewardVideoAd slotId:(NSString *)slotId;

/**
 * 通知激励素材加载或选广告失败。
 *
 * @param rewardVideoAd 当前激励广告实例。
 * @param error 素材加载或选广告失败原因。
 * @note 视频预下载失败不影响广告加载结果。
 */
- (void)rewardVideoLoadToFailed:(OSETRewardVideoAd *)rewardVideoAd error:(NSError *)error;

/** 激励视频点击 */
- (void)rewardVideoDidClick:(OSETRewardVideoAd *)rewardVideoAd;

/** 激励广告已曝光。 */
- (void)rewardVideoDidExposured:(OSETRewardVideoAd *)rewardVideoAd;

/** 激励视频关闭；checkString 与 adRequestId 一致。 */
- (void)rewardVideoDidClose:(OSETRewardVideoAd *)rewardVideoAd checkString:(NSString *)checkString;
/**
 * 通知激励视频播放出错。
 *
 * @param rewardVideoAd 当前激励广告实例。
 * @param error 播放器错误。
 */
- (void)rewardVideoPlayError:(OSETRewardVideoAd *)rewardVideoAd error:(NSError *)error;
/** 激励视频播放结束；奖励结果单独交付。 */
- (void)rewardVideoPlayEnd:(OSETRewardVideoAd *)rewardVideoAd checkString:(NSString *)checkString;
/** 激励视频开始播放。 */
- (void)rewardVideoPlayStart:(OSETRewardVideoAd *)rewardVideoAd checkString:(NSString *)checkString;
/** 奖励结果已交付；回调前写入verify、rewardType和rewardExtra，每次展示最多通知一次。 */
- (void)rewardVideoOnReward:(OSETRewardVideoAd *)rewardVideoAd checkString:(NSString *)checkString;
/** 验奖接口返回结果；与观看达标回调分别交付。 */
- (void)rewardVideoRequestOnReward:(OSETRewardVideoAd *)rewardVideoAd
                       checkString:(NSString *)checkString
                    withRequestData:(NSDictionary *)requestData;
/** 旧拼写兼容回调；仅在未实现 withRequestData: 时调用，新接入请使用正确拼写。 */
- (void)rewardVideoRequestOnReward:(OSETRewardVideoAd *)rewardVideoAd
                       checkString:(NSString *)checkString
                   withRequsetData:(NSDictionary *)requestData;


@end


/** 激励视频广告入口；宿主持有至展示和奖励回调结束。 */
@interface OSETRewardVideoAd : OSETBaseAd
/// 加载、播放与奖励事件接收器，弱引用；宿主负责维持代理生命周期。
@property (nonatomic,weak) id <OSETRewardVideoAdDelegate> delegate;
/// 宿主聚合广告位ID。
@property(nonatomic,readonly,copy)NSString * slotId;
/// 按广告位disc_ratio折算的eCPM，单位分，四舍五入为整数；加载成功后可读，初始值为-1。
@property(nonatomic,readonly,assign)NSInteger eCPM;
/// 当前广告请求ID按旧版验奖规则生成的校验串，未加载时为空字符串。
@property (atomic, copy, readonly) NSString *adRequestId;
/// 媒体用户标识；在加载前设置，未设置时验奖参数为空字符串。
@property (nonatomic, copy) NSString *userId;
/// 奖励名称；在加载前设置，未设置时为空字符串。
@property (nonatomic, copy) NSString *rewardName;
/// 奖励数量；在加载前设置，负数按零处理。
@property (nonatomic, assign) NSInteger rewardAmount;
/// 媒体透传的扁平 JSON 对象字符串；在加载前设置，未设置时为空字符串。
@property (nonatomic, copy) NSString *mediaExtra;

/// 最近奖励的校验结果；内置素材开启reward_verify时取服务端结果，否则取渠道或本地结果。
@property (nonatomic, assign, readonly) BOOL verify;
/// 最近交付的奖励类型；初始或新展示开始时为None，关闭后保留。
@property (nonatomic, assign, readonly) OSETRewardType rewardType;
/// 最近奖励的扩展字典，保存顶层快照；无扩展或重置时为空字典，关闭后保留。
@property (nonatomic, copy, readonly) NSDictionary<NSString *, id> *rewardExtra;

/** 返回当前广告是否仍有效且可以展示；建议在展示前查询。 */
- (BOOL)isAdValid;

/** 使用聚合广告位 ID 初始化激励视频广告，复制保存 slotId。 */
- (instancetype)initWithSlotId:(NSString *)slotId;
/** 使用聚合广告位与媒体用户标识初始化激励广告。 */
- (instancetype)initWithSlotId:(NSString *)slotId withUserId:(NSString *)userId;
/** 发起激励广告加载；加载结果通过代理通知。 */
- (void)loadRewardAdData;
/**
 * 展示已加载的激励视频广告，应在加载成功后调用。
 * @param rootViewController 当前控制器
 */
- (void)showRewardFromRootViewController:(UIViewController *)rootViewController;
/** 主动核对当前广告的 checkString；响应经成功或失败回调交付。 */
- (void)checkServerWith:(NSString *)checkString
                success:(void (^)(id responseObject))successful
                failure:(void (^)(NSError *error))failure;
/** 旧拼写兼容方法；新接入请使用 checkServerWith:success:failure:。 */
- (void)checkRerverWith:(NSString *)checkString
                success:(void (^)(id responseObject))successful
                failure:(void (^)(NSError *error))failure;


@end

NS_ASSUME_NONNULL_END
