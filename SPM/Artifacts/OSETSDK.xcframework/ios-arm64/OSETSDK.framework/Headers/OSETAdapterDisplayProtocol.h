#import <OSETSDK/OSETDisplayProtocol.h>

NS_ASSUME_NONNULL_BEGIN

@class OSETNativeAdRenderer;

/** 新增展示事件，与既有渠道事件分别定义，不改变旧枚举值。 */
typedef NS_ENUM(NSInteger, OSETAdapterAdEvent) {
    OSETAdapterAdEventRenderSuccess,
    OSETAdapterAdEventWillClose
};
/** 新增展示事件接收器；适配器复制保存，不得强捕获宿主。 */
typedef void (^OSETAdapterAdEventHandler)(OSETAdapterAdEvent event, UIView *_Nullable view, NSError *_Nullable error);

/** 适配器扩展展示能力；旧渠道只实现原展示协议仍可使用。 */
@protocol OSETAdapterDisplayProtocol <OSETDisplayProtocol>
@optional
/** 绑定新增展示事件，置nil时停止交付。 */
- (void)setOsetAdapterEventHandler:(nullable OSETAdapterAdEventHandler)handler;
/** 返回渠道自渲染协调器；未实现时使用聚合的通用注册桥。 */
- (nullable OSETNativeAdRenderer *)nativeRenderer;
/** 返回不持有广告运行状态的查询素材快照；不支持或未获准时返回nil。 */
- (nullable OSETNativeDataAdObject *)materialSnapshot;
/** 取消当前广告的视频预下载，保留已缓存文件。 */
- (void)cancelVideoCache;
/** 绑定达到奖励阈值的请求；由聚合按宿主参数完成奖励校验。 */
- (void)setOsetRewardRequestHandler:(nullable dispatch_block_t)handler;
/** 渠道是否自行保证同一广告只展示一次。 */
- (BOOL)managesPresentationState;
/** 在失败的展示解绑后，由厂商展示对象继续转发一次真实关闭。回调不得延长展示对象的生命周期。 */
- (void)observeCloseAfterFailedPresentation:(dispatch_block_t)close;
/** 更新模板视频的初始静音设置。 */
- (void)setVideoMuted:(BOOL)muted;
/** 当前广告是否要求聚合执行服务端奖励校验。 */
- (BOOL)requiresServerRewardVerification;
/** 将奖励校验结果交回当前渠道展示页。 */
- (void)completeRewardVerification:(BOOL)valid;
/** 是否在交付可挂载视图后，通过事件另行通知真实渲染结果。 */
- (BOOL)reportsRenderResultAsEvent;
/** 返回模板是否使用宿主容器宽度及素材内容高度。 */
- (BOOL)usesContainerWidth;
- (BOOL)usesContentHeight;
@end

NS_ASSUME_NONNULL_END
