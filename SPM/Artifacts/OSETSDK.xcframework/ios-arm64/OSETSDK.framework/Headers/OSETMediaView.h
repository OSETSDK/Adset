//
//  OSETMediaView.h
//  YhsADSProject
//
//  Created by Shens on 29/5/2025.
//

#import <UIKit/UIKit.h>
#import <OSETSDK/OSETNativeDataAdObject.h>
#import <OSETSDK/OSETDisplayProtocol.h>

NS_ASSUME_NONNULL_BEGIN
@class OSETMediaView;
/** 自渲染媒体视图的播放事件及兼容点击接口；由媒体视图弱引用代理。 */
@protocol OSETMediaViewDelegate <NSObject>

@optional

/**
 * 保留的媒体点击兼容回调；当前媒体视图实现未主动发送此回调。
 * @param mediaView 播放器实例
 */
- (void)OSETMediaViewDidTapped:(OSETMediaView *)mediaView;
/**
 * 播放完成回调
 *
 * @param mediaView 播放器实例
 */
- (void)OSETMediaViewDidPlayFinished:(OSETMediaView *)mediaView;

/**
 * 通知媒体视图的视频生命周期事件。
 *
 * @param mediaView 当前媒体视图。
 * @param event 本次视频生命周期事件。
 * @param duration 视频总时长，单位毫秒；未知为0。
 * @param position 当前播放位置，单位毫秒；未知为0。
 * @param error 播放错误；非错误事件可为nil。
 * @note 在主线程回调。
 */
- (void)OSETMediaView:(OSETMediaView *)mediaView videoEvent:(OSETChannelVideoEvent)event duration:(int64_t)duration position:(int64_t)position error:(nullable NSError *)error;

@end


/** 自渲染视频容器，绑定素材并提供播放控制；宿主持有并布局，移出窗口后暂停自有播放器。 */
@interface OSETMediaView : UIView
/// 当前绑定的自渲染素材；替换时重置原播放状态并绑定新素材。
@property (nonatomic, strong, nullable) OSETNativeDataAdObject * dataObject;

/// 媒体播放事件接收器，弱引用；宿主负责维持代理生命周期。
@property (nonatomic, weak) id <OSETMediaViewDelegate> delegate;

/** 视频总时长，单位毫秒；未准备完成时为0。 */
- (CGFloat)videoDuration;
/** 当前播放位置，单位毫秒。 */
- (CGFloat)videoPlayTime;
/** 播放或恢复视频；本视图创建的播放器在结束后从头重播，渠道媒体视图转发至渠道播放接口。 */
- (void)play;
/** 手动暂停；本视图创建的播放器需调用play，或调用stop后点击播放按钮恢复；渠道媒体视图转发至渠道暂停接口。 */
- (void)pause;
/** 暂停播放；本视图创建的播放器同时回到开头并显示封面和播放按钮，渠道媒体视图仅转发暂停。 */
- (void)stop;

/**
 * 设置自有素材播放器的静音状态；第三方渠道媒体视图不通过此入口控制声音。
 * @param flag 是否静音
 */
- (void)muteEnable:(BOOL)flag;

/**
 * 设置本媒体视图播放按钮的图片和尺寸。
 *
 * @param image 播放按钮图片；nil时使用默认播放符号。
 * @param size 按钮尺寸，单位pt；宽、高分别在非正时回退为48。
 * @note 渠道媒体视图的按钮不受影响。
 */
- (void)setPlayButtonImage:(nullable UIImage *)image size:(CGSize)size;

@end

NS_ASSUME_NONNULL_END
