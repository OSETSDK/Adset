#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/** Demo远程素材图片视图；视图持有请求，重新加载或销毁时取消旧请求。 */
@interface OSETDemoRemoteImageView : UIImageView

/**
 异步加载图片并在主线程更新；新请求会清空旧图，失效回调不再写入视图。
 @param URL 素材地址；nil表示取消加载并清空图片。
 @note 由主线程调用；复用视图时调用本方法即可隔离旧请求。
 */
- (void)loadImageWithURL:(nullable NSURL *)URL;

@end

NS_ASSUME_NONNULL_END
