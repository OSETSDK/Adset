#import <OSETSDK/OSETAdLoadContext.h>

NS_ASSUME_NONNULL_BEGIN

/** 渠道新增加载参数，保持原加载上下文头文件兼容。 */
@interface OSETAdLoadContext (Adapter)
/// 本轮激励用户标识；复制保存，未知时为空串，其他广告类型忽略。
@property (nonatomic, copy) NSString *rewardUserId;
/// 渠道加载时需要的宿主控制器，不延长宿主生命周期。
@property (nonatomic, weak, nullable) UIViewController *rootViewController;
/// 给需要在加载时预留开屏底部区域的渠道使用的容器。
@property (nonatomic, strong, readonly, nullable) UIView *splashBottomContainer;

/** 将当次展示的底部视图挂入加载时的容器，未预留容器时返回底部视图。 */
- (nullable UIView *)prepareSplashBottomContainerWithView:(nullable UIView *)bottomView;
@end

NS_ASSUME_NONNULL_END
