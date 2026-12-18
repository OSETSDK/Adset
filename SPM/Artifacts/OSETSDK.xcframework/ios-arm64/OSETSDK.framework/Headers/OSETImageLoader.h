#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef void (^OSETImageCompletion)(UIImage * _Nullable image, NSError * _Nullable error);

@class AVAsset;

/** 单次封面加载任务，由展示视图持有；取消后不再交付结果。 */
@interface OSETVideoCoverRequest : NSObject
/** 取消异步提帧并丢弃图片下载的迟到结果，不影响视频播放。 */
- (void)cancel;
@end

/**
 * 进程共享的图片与视频封面加载入口。
 * 优先复用宿主SDWebImage，否则使用SDK图片缓存和下载器；内部磁盘缓存在空闲时维护。
 */
@interface OSETImageLoader : NSObject

+ (instancetype)sharedLoader;

/** 从 SDK 资源包读取默认灰色广告角标，供只接受 UIImage 的接口使用。 */
+ (nullable UIImage *)defaultAdMarkImage;

/** 从 SDK 资源包读取已包含广告文字的完整标识，显示时按原比例缩放。 */
+ (nullable UIImage *)defaultAdTextMarkImage;

- (void)downloadImageWithURL:(NSURL *)url
                  completion:(nullable OSETImageCompletion)completion;

/**
 * 加载真实封面图片；无封面地址时异步提取视频首帧，结果在主线程交付。
 * @param imageURL 服务端封面图片地址；非空时仅走图片加载。
 * @param videoURL 无封面且无现有媒体资产时使用的视频地址。
 * @param asset 可复用的播放资产，避免为提帧重新创建资产。
 * @param completion 独立封面结果；失败不决定视频是否可播放。
 * @return 由调用方持有的可取消任务。
 */
- (OSETVideoCoverRequest *)loadVideoCoverWithImageURL:(nullable NSURL *)imageURL
                                          videoURL:(nullable NSURL *)videoURL
                                             asset:(nullable AVAsset *)asset
                                        completion:(nullable OSETImageCompletion)completion;


- (void)clearMemoryCache;

@end

NS_ASSUME_NONNULL_END
