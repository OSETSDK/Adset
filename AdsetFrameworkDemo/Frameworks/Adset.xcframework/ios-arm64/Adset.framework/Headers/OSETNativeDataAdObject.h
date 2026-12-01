//
//  OSETNativeDataAdObject.h
//  YhsADSProject
//
//  Created by Shens on 22/5/2025.
//

#import <Foundation/Foundation.h>
NS_ASSUME_NONNULL_BEGIN

/** 自渲染素材或普通素材查询快照；查询快照不持有广告运行模型，不参与自渲染注册。 */
@interface OSETNativeDataAdObject : NSObject
/// 是否为普通素材查询快照；YES 时只能读取素材，不能传给 OSETNativeAdRenderer 注册。
@property (nonatomic, assign, readonly, getter=isMaterialSnapshot) BOOL materialSnapshot;
/// 素材是否有效；查询快照保存查询当时结果，自渲染对象继续实时校验原广告状态。
@property (nonatomic, assign, readonly, getter=isReady) BOOL ready;
/// 对外素材标识，copy 保存当前素材的服务端 bid_id；快照不持有内部素材模型。
@property (nonatomic, copy, readonly) NSString *materialId;
/// 素材 ast 原始字符串样式。
@property (nonatomic, copy, readonly) NSString *style;
/// 视频地址；无视频时为空串。
@property (nonatomic, copy, readonly) NSString *videoUrl;
/// 素材 MIME 字段或资源扩展名；缺失时为空串。
@property (nonatomic, copy, readonly) NSString *mime;
/// 素材宽度，单位像素；视频取封面宽度，图片取首图宽度，未知为0。
@property (nonatomic, assign, readonly) NSInteger width;
/// 素材高度，单位像素；视频取封面高度，图片取首图高度，未知为0。
@property (nonatomic, assign, readonly) NSInteger height;
/// 素材类型：图片为1，视频为2。
@property (nonatomic, assign, readonly) NSInteger materialType;
/// 服务端视频时长，单位秒；无视频信息时为0。
@property (nonatomic, assign, readonly) NSInteger duration;
/// 素材交互配置是否具备摇动能力，不受本地禁止摇动或展示状态影响。
@property (nonatomic, assign, readonly, getter=isSupportShake) BOOL supportShake;
/// 素材品牌；优先 source，缺失时取 adset_name。
@property (nonatomic, copy, readonly) NSString *brand;
/// 素材落地页地址。
@property (nonatomic, copy, readonly) NSString *landUrl;
/// 素材请求标识，缺失时为空字符串。
@property (nonatomic, copy, readonly) NSString *reqId;
/// 服务端 interact_type 原始值，不使用内部路由枚举。
@property (nonatomic, assign, readonly) NSInteger interactionType;
/// 应用下载地址；优先 app_info.download_url，缺失时取素材 download_url。
@property (nonatomic, copy, readonly) NSString *downloadUrl;
/// 素材是否有效；查询快照保留查询时的结果，不代表可以重新展示。
@property (nonatomic, readonly, getter=isAdValid) BOOL adValid;
/// 广告标题。
@property (nonatomic, copy) NSString *title;

/// 广告描述文案。
@property (nonatomic, copy) NSString *desc;

/// 素材图片字典数组，copy 保存顶层数组；每项含 url、width 和 height，尺寸单位为像素。
@property (nonatomic, copy) NSArray *imageList;
/// 广告按钮文案；自有信息流空值默认“了解详情”，其他素材以实际返回为准。
@property (nonatomic, copy) NSString *buttonText;

/// 应用图标地址。
@property (nonatomic, copy) NSString *appIconUrl;
/// 推广应用名称。
@property (nonatomic, copy) NSString *appName;

/// 素材是否按视频广告展示。
@property (nonatomic, assign) BOOL isVideoAd;
/// 映射素材时的摇动提示状态；展示交互仍会叠加当前禁摇设置。
@property (nonatomic, assign) BOOL isShake;

/// 广告标识图片地址。
@property (nonatomic, copy) NSString * adIconUrl;
/// 视频封面图片地址；没有真实封面地址时为空，不返回视频文件地址。
@property (nonatomic, copy) NSString *coverUrl;
/// 视频封面宽度的字符串表示，单位像素。
@property (nonatomic, copy) NSString *coverWidth;
/// 视频封面高度的字符串表示，单位像素。
@property (nonatomic, copy) NSString *coverHeight;

/// 推广应用版本名。
@property (nonatomic, copy) NSString *appVersion;
/// 推广应用开发者名称。
@property (nonatomic, copy) NSString *devName;
/// 推广应用包名，copy 保存服务端原值。
@property (nonatomic, copy) NSString *packageName;
/// 推广应用权限说明。
@property (nonatomic, copy) NSString *permissionInfo;
/// 推广应用权限详情页地址。
@property (nonatomic, copy) NSString *permissionsUrl;
/// 推广应用隐私政策页地址。
@property (nonatomic, copy) NSString *privacyUrl;
/// 按广告位disc_ratio折算的eCPM，单位分，四舍五入为整数；初始值为-1。
@property(nonatomic,readonly,assign)NSInteger eCPM;


/// 是否绑定自有素材的运行模型；普通素材查询快照为 NO。
@property (nonatomic, assign) BOOL isSS;

@end

NS_ASSUME_NONNULL_END
