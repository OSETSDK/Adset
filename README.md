# Adset iOS SDK 接入指南

本文按正式 SDK／Pod `8.0.0.0` 说明接入，Framework、Pod 和 SPM 的导入模块均为 `Adset`。

## Demo 工程

- [AdsetFrameworkDemo](AdsetFrameworkDemo/AdsetFrameworkDemo.xcodeproj)：手动接入配套的正式 `Adset.xcframework` 与 `OSETSDK.bundle`。
- [AdsetPodDemo](AdsetPodDemo/Podfile)：从正式 Specs 仓库 `https://github.com/OSETSDK/Adset.git` 接入 `Adset >= 8.0.0.0`，安装后打开 `AdsetPodDemo.xcworkspace`。
- [AdsetSPMDemo](AdsetSPMDemo/AdsetSPMDemo.xcodeproj)：从同一正式仓库接入 SPM 产品 **Adset**，最低包版本 `8.0.0`，可更新至 `9.0.0` 之前，对应最低 SDK `8.0.0.0`。
- 三个 Demo 共用 `Shared/` 中预置的示例媒体 ID 和广告位，可在设置页和对应广告页更换。真机运行前选择签名团队。

FrameworkDemo 和 CocoaPods 使用同一份正式产物。SPM 接入随独立版本标签开放。

## 1. 安装

当前主工程及 Demo 的部署下限为 **iOS 15.0**，Pod 最低支持 **iOS 13.0**。

### 1.1 CocoaPods

```ruby
source 'https://github.com/OSETSDK/Adset.git'

platform :ios, '15.0'
target 'YourApp' do
  pod 'Adset', '>= 8.0.0.0',
      :source => 'https://github.com/OSETSDK/Adset.git'
end
```

执行 `pod install --repo-update`，打开生成的 `.xcworkspace`。升级使用 `pod update Adset --repo-update`；已有其他Specs源时保留。

### 1.2 手动导入

1. 将交付包里的 `Adset.xcframework` 加入宿主 target，静态 Framework 选择 **Do Not Embed**。
2. 将 `OSETSDK.bundle` 加入 **Copy Bundle Resources**，保留随包提供的隐私清单。
3. 参考 SDK 附带的 Demo 配置系统库和链接参数，包括 `-ObjC`、`sqlite3`、`z` 和所需系统 Framework。集成第三方渠道时，按对应渠道的说明添加 Framework、资源及配置。

Objective-C 使用 `#import <Adset/OSETSDK.h>`。Swift 使用 `import Adset`。

### 1.3 Swift Package Manager（SPM）

正式仓库地址为 `https://github.com/OSETSDK/Adset.git`。SPM 使用三段语义版本：包标签 **`8.0.0`** 对应 SDK／Pod **`8.0.0.0`**；SDK 版本通过 `[OSETManager version]` 查询。SPM 标签发布后按以下步骤接入。

1. 在 Xcode 选择 **File → Add Package Dependencies**，填写正式仓库地址。
2. 选择 **Up to Next Major Version**，最低版本填 `8.0.0`，将产品 **Adset** 添加到 App target。
3. 在 App target 的 **Other Linker Flags** 保留 `$(inherited)` 并添加 `-ObjC`。
4. Objective-C 使用 `#import <Adset/OSETSDK.h>`；Swift 使用 `import Adset`，共享设置调用 `OSETSettings.shared()`。

Package 自动携带 `Adset.xcframework`、`OSETSDK.bundle`、`PrivacyInfo.xcprivacy` 及所需系统 Framework、`sqlite3` 和 `z`。SDK 支持 SwiftPM 模块中的嵌套资源包，宿主无需手动复制 SDK 资源；权限、初始化和广告接口仍按本文配置。同一 App target 只选择 CocoaPods、手动 Framework 或 SPM 中的一种方式。

Swift Package 清单也可这样声明：

```swift
.package(url: "https://github.com/OSETSDK/Adset.git", from: "8.0.0")
```

对应 target 添加 `.product(name: "Adset", package: "Adset")`；上述声明兼容 `swift-tools-version:5.3`。

### 1.4 宿主配置

| 配置项                           | 用途与配置方式                                                                                                                                                                 |
| ----------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| ATT（需要IDFA时配置） | SDK读取系统跟踪授权状态，不主动申请。需要IDFA时，由App配置 `NSUserTrackingUsageDescription` 并申请ATT授权；未授权时SDK使用全零IDFA。[Apple 说明](https://developer.apple.com/documentation/apptrackingtransparency) |
| `LSApplicationQueriesSchemes` | 查询其他App跳转能力的Scheme白名单，按渠道要求添加到 `Info.plist`。[Apple 说明](https://developer.apple.com/documentation/bundleresources/information-property-list/lsapplicationqueriesschemes) |
| `PrivacyInfo.xcprivacy`       | 隐私清单。保留SDK附带文件，补充App自身的数据收集及API使用声明。[Apple 说明](https://developer.apple.com/documentation/bundleresources/privacy-manifest-files)                                        |

集成第三方渠道时，如该渠道要求 `SKAdNetworkItems` 广告归因配置，按其接入说明添加。

网络请求默认使用 HTTPS。素材或渠道需要访问 HTTP 时，按实际域名配置 ATS 例外。[Apple ATS 配置](https://developer.apple.com/documentation/BundleResources/Information-Property-List/NSAppTransportSecurity/NSAllowsArbitraryLoads)

## 2. SDK 初始化

使用媒体ID初始化，成功后再加载广告。

### 2.1 初始化

只需媒体ID，无需媒体密钥；第三方渠道密钥按渠道要求配置。

`success == YES` 表示本地服务已就绪，可发起广告加载；网络配置在后台异步刷新，广告是否可用以加载回调为准。初始化后沿用首次媒体ID，切换账号需重启App。

```objectivec
#import <Adset/OSETSDK.h>

[OSETManager configureWithAppId:@"媒体ID"
                    completion:^(BOOL success, NSError * _Nullable error) {
    if (!success) {
        NSLog(@"OSET 初始化失败: %@", error);
        return;
    }
    // 本地服务就绪后发起广告加载，以加载回调为准。
}];
```

也可调用 `[OSETManager configure:@"媒体ID"]`，该方法无完成回调；通过 `[OSETManager checkConfigure]` 查询本地服务是否就绪。`[OSETManager version]` 返回SDK版本。

### 2.2 共享设置

以下设置均为可选，可在初始化前后修改：

```objectivec
OSETSettings *settings = OSETSettings.shared;
settings.personalAdsEnabled = YES;       // 个性化广告，默认YES。
settings.programRecommendState = YES;    // 程序化推荐，默认YES。
settings.locationCollectionEnabled = NO; // 禁止SDK主动采集定位；SDK不负责申请定位权限。
settings.disableShake = YES;             // 禁用SDK摇动交互，默认NO。
settings.logsEnabled = YES;              // 日志总开关，默认YES。
```

关闭主动定位后，可通过 `settings.location` 提供位置，nil时使用零坐标。Release已裁剪的日志无法通过运行时开关恢复。

## 3. 广告接入

示例位于宿主控制器中，`self.slotId` 替换为对应广告位ID。广告对象、返回视图及Renderer使用strong属性持有，关闭或解绑后释放；尺寸单位均为pt。加载、展示和视图操作放在主线程。

加载失败通过以下回调返回 `NSError`，重试时机由业务决定：

| 广告类型 | 加载失败回调 |
| --- | --- |
| Banner | `bannerLoadToFailed:error:` |
| 开屏 | `splashDidReceiveFail:error:` |
| 插屏 | `interstitialLoadToFailed:error:` |
| 激励视频 | `rewardVideoLoadToFailed:error:` |
| 模板信息流 | `nativeExpressAdFailedToLoad:error:` |
| 自渲染信息流 | `nativeDataAdFailedToLoad:error:` |

### 3.1 Banner

实现 `OSETBannerAdDelegate`，持有 `bannerAd` 和 `currentBannerView`；容器尺寸确定后加载。

```objectivec
CGRect rect = CGRectMake(0, 0, CGRectGetWidth(self.bannerContainer.bounds), 70);
// 使用默认左图右文模板时，将rect改为CGRectZero。
self.bannerAd = [[OSETBannerAd alloc] initWithSlotId:self.slotId
                                  rootViewController:self
                                                rect:rect];
self.bannerAd.delegate = self;
[self.bannerAd loadAdData];
```

自有AdSet Banner按传入宽高自动选择模板：

| 传入的宽高 | 展示宽高 | 模板 |
| --- | --- | --- |
| 宽度和高度均为有限正数 | 使用传入的宽度和高度。 | 纯媒体模板：图片或视频区域占满Banner，不显示标题和描述。 |
| 任一宽高为0、负数或非有限值，或传入 `CGRectZero` | 宽高整组回退为320×70pt。 | 默认左图右文模板；标题和描述均为空时，媒体区域占满容器。 |

显式传入320×70仍是纯媒体模板；高度传0会整组回退320×70，不保留传入宽度。Banner高度不按内容自适应，宿主按返回View尺寸预留空间。第三方渠道遵循其SDK规则。

```objectivec
- (void)bannerDidReceiveSuccess:(id)bannerView slotId:(NSString *)slotId {
    if (![bannerView isKindOfClass:UIView.class]) return;
    [self.currentBannerView removeFromSuperview];
    self.currentBannerView = (UIView *)bannerView;
    [self.bannerContainer addSubview:self.currentBannerView];
}

- (void)bannerDidClose:(id)bannerView {
    if (bannerView != self.currentBannerView) return;
    [self.currentBannerView removeFromSuperview];
    self.currentBannerView = nil;
}
```

### 3.2 开屏与插屏

展示前查询 `isAdValid`；素材返回开关开启时，可用 `getMaterialData` 查询开屏／插屏素材快照。

#### 开屏

实现 `OSETSplashAdDelegate`，持有 `splashAd`；当前场景窗口可用后加载。`bottomView` 由宿主创建并设置高度。

```objectivec
- (void)loadSplashWithBottomView:(UIView *)bottomView {
    UIWindow *window = self.view.window;
    if (!window || self.splashAd) return;

    self.splashAd = [[OSETSplashAd alloc] initWithSlotId:self.slotId
                                                window:window
                                            bottomView:bottomView];
    self.splashAd.delegate = self;
    [self.splashAd loadSplashAd];
}

- (void)splashDidReceiveSuccess:(id)splashAd slotId:(NSString *)slotId {
    if (splashAd != self.splashAd || ![self.splashAd isAdValid]) return;
    [self.splashAd showSplashAd];
}

- (void)splashLoadToFailed:(id)splashAd error:(NSError *)error {
    if (splashAd != self.splashAd) return;
    NSLog(@"开屏加载失败：%@", error);
    self.splashAd = nil;
}

- (void)splashAdExposuredToFailed:(id)splashAd error:(NSError *)error {
    NSLog(@"开屏展示失败：%@", error);
    self.splashAd = nil;
}

- (void)splashDidClose:(id)splashAd {
    self.splashAd = nil;
}
```

#### 插屏

实现 `OSETInterstitialAdDelegate`，持有 `interstitialAd`。加载成功后在业务入口调用 `showLoadedInterstitial`。

```objectivec
- (void)loadInterstitial {
    self.interstitialAd = [[OSETInterstitialAd alloc] initWithSlotId:self.slotId];
    self.interstitialAd.delegate = self;
    [self.interstitialAd loadInterstitialAdData];
}

- (void)interstitialDidReceiveSuccess:(id)interstitialAd slotId:(NSString *)slotId {
    if (interstitialAd != self.interstitialAd) return;
    NSLog(@"插屏已加载：%@", slotId);
}

- (void)showLoadedInterstitial {
    if (!self.view.window || ![self.interstitialAd isAdValid]) return;
    [self.interstitialAd showInterstitialFromRootViewController:self];
}

- (void)interstitialDidClose:(id)interstitialAd {
    if (interstitialAd == self.interstitialAd) self.interstitialAd = nil;
}
```

### 3.3 激励视频

实现 `OSETRewardVideoAdDelegate`，持有 `rewardVideoAd`。用户和奖励参数在加载前设置，加载后修改于下一次加载生效。

```objectivec
self.rewardVideoAd = [[OSETRewardVideoAd alloc] initWithSlotId:self.slotId
                                                withUserId:@"当前业务用户ID"];
self.rewardVideoAd.delegate = self;
self.rewardVideoAd.rewardName = @"金币";
self.rewardVideoAd.rewardAmount = 10;
self.rewardVideoAd.mediaExtra = @"{\"order_id\":\"业务订单ID\"}";
[self.rewardVideoAd loadRewardAdData];
```

| 参数 | 约定 |
| --- | --- |
| `userId` | 媒体用户标识，也可在 `initWithSlotId:` 后设置。自有渠道开启服务端验奖时必须非空；缺失时本地拒绝验奖请求，返回 200006，不能按验奖成功发奖。 |
| `rewardName` | 奖励名称，默认空字符串。 |
| `rewardAmount` | 奖励数量，负数按0处理。 |
| `mediaExtra` | 媒体透传的扁平 JSON 对象字符串，默认空字符串；业务订单等信息放在这里。 |
| `adRequestId` / `checkString` | `adRequestId` 是当前广告的校验串，加载前为空；播放、关闭及奖励回调中的 `checkString` 与之对应。 |

加载成功后查询 `isAdValid` 再展示；仅按奖励回调处理发奖，不以播放结束或关闭作为发奖依据。

```objectivec
- (void)rewardVideoDidReceiveSuccess:(OSETRewardVideoAd *)ad slotId:(NSString *)slotId {
    if (ad != self.rewardVideoAd) return;
    NSLog(@"激励视频已加载：%@", slotId);
}

- (void)showLoadedRewardVideo {
    if (!self.view.window || ![self.rewardVideoAd isAdValid]) return;
    [self.rewardVideoAd showRewardFromRootViewController:self];
}

- (void)rewardVideoOnReward:(OSETRewardVideoAd *)ad checkString:(NSString *)checkString {
    if (ad != self.rewardVideoAd) return;
    if (!ad.verify) {
        NSLog(@"奖励未通过校验：%@，结果：%@", checkString, ad.rewardExtra);
        return;
    }
    NSLog(@"奖励有效：%@，类型：%ld", checkString, (long)ad.rewardType);
    // 按业务规则处理rewardType和rewardExtra；以本次校验串及业务订单做幂等，避免重复发奖。
}

- (void)rewardVideoRequestOnReward:(OSETRewardVideoAd *)ad
                       checkString:(NSString *)checkString
                    withRequestData:(NSDictionary *)requestData {
    if (ad != self.rewardVideoAd) return;
    NSLog(@"验奖请求结果：%@，%@", checkString, requestData);
    // 记录或展示接口结果；不要与rewardVideoOnReward:checkString:重复发奖。
}

- (void)rewardVideoDidClose:(OSETRewardVideoAd *)ad checkString:(NSString *)checkString {
    NSLog(@"激励视频已关闭：%@", checkString);
    if (ad == self.rewardVideoAd) self.rewardVideoAd = nil;
}
```

奖励规则：

- 自有渠道开启服务端验奖时，SDK自动请求验奖，响应 `code=0` 且 `is_valid=true` 才将 `verify` 设为YES；未开启时按本地达标结果交付。第三方渠道使用各自的验奖结果。
- 一次有效展示最多交付一次 `rewardVideoOnReward:checkString:`。回调前更新 `verify`、`rewardType`、`rewardExtra`；奖励类型0为初始值、1为正常奖、3为渠道兜底奖，其他值按业务处理。
- `checkString` 关联本次广告；业务按该标识及订单幂等处理。验奖请求结果回调仅用于记录结果，不重复发奖。
- 可选的主动复核：`checkServerWith:success:failure:`，传当前广告的 `adRequestId` 或 `checkString`；须已开启服务端验奖且校验串匹配。该调用不会自动重发奖励回调。

视频自动缓存，加载成功即可展示。可按需实现 `rewardVideoPlayStart:checkString:`、`rewardVideoPlayEnd:checkString:` 和 `rewardVideoPlayError:error:`。

### 3.4 模板信息流

实现 `OSETNativeAdDelegate`，持有 `nativeAd` 和 `currentTemplateView`。加载前确定 `templateContainer` 宽度。

```objectivec
self.nativeAd = [[OSETNativeAd alloc] initWithSlotId:self.slotId
                                              size:CGSizeMake(CGRectGetWidth(self.templateContainer.bounds), 0)
                                rootViewController:self];
self.nativeAd.delegate = self;
[self.nativeAd loadAdData];
```

自有AdSet模板尺寸：

| 项目 | 规则 |
| --- | --- |
| 宽度 | 优先使用传入的有限正数；无效时依次取父容器、控制器视图、窗口宽度，最后兜底320pt。未指定有效宽度时，挂载后跟随父容器。 |
| 左图右文、左文右图高度 | 固定120pt。 |
| 上图下文高度 | 媒体区域180pt，加可见标题、最多两行描述、按钮及间距；无文案和按钮时为180pt。 |

传入高度仅用于初始frame，布局后会按内容重算。挂载后按返回View实际高度更新容器或列表行高；宽度变化时重新布局。第三方渠道按其SDK规则处理。

```objectivec
- (void)nativeExpressAdLoadSuccessWithNative:(id)native
                        nativeExpressViews:(NSArray *)views {
    if (native != self.nativeAd) return;
    id firstView = views.firstObject;
    if (![firstView isKindOfClass:UIView.class]) return;

    [self.currentTemplateView removeFromSuperview];
    self.currentTemplateView = (UIView *)firstView;
    [self.templateContainer addSubview:self.currentTemplateView];
    [self updateTemplateContainerHeight];
}

- (void)updateTemplateContainerHeight {
    [self.currentTemplateView setNeedsLayout];
    [self.currentTemplateView layoutIfNeeded];

    // 以下为frame布局示例；Auto Layout接入时改为更新容器高度约束。
    CGFloat height = CGRectGetHeight(self.currentTemplateView.bounds);
    if (height > 0) {
        CGRect frame = self.templateContainer.frame;
        frame.size.height = height;
        self.templateContainer.frame = frame;
    }
}

- (void)nativeExpressAdDidClose:(id)nativeExpressView {
    if (nativeExpressView != self.currentTemplateView) return;
    [self.currentTemplateView removeFromSuperview];
    self.currentTemplateView = nil;
}
```

### 3.5 自渲染信息流

实现 `OSETNativeDataAdDelegate`、`OSETNativeAdRendererDelegate`，持有 `nativeDataAd` 和 `nativeRenderer`。示例中的标题、按钮、图片和媒体容器由宿主布局，加载前确定容器宽高。

```objectivec
- (void)loadNativeDataAd {
    self.nativeDataAd = [[OSETNativeDataAd alloc] initWithSlotId:self.slotId
                                                          size:self.nativeContainer.bounds.size
                                            rootViewController:self];
    self.nativeDataAd.delegate = self;
    [self.nativeDataAd loadAdData];
}

- (void)nativeDataAdLoadSuccessWithNative:(id)native
                       nativeDataObjects:(NSArray<OSETNativeDataAdObject *> * _Nullable)objects {
    if (native != self.nativeDataAd) return;
    OSETNativeDataAdObject *data = objects.firstObject;
    if (![data isAdValid]) return;

    [self clearNativeDataAdView];
    self.nativeTitleLabel.text = data.title;
    [self.nativeActionButton setTitle:data.buttonText forState:UIControlStateNormal];
    self.nativeContainer.hidden = NO;

    self.nativeRenderer = [[OSETNativeAdRenderer alloc] init];
    self.nativeRenderer.delegate = self;
    self.nativeRenderer.viewController = self;
    [self.nativeRenderer registerContainerView:self.nativeContainer withDataObject:data];
    [self.nativeRenderer registerClickableViews:@[self.nativeContainer, self.nativeActionButton]
                                 creativeViews:@[self.nativeActionButton]];
    [self.nativeRenderer registerCloseView:self.nativeCloseButton];

    self.nativeImageView.hidden = data.isVideoAd;
    if (data.isVideoAd) {
        UIView *mediaView = self.nativeRenderer.mediaView;
        mediaView.frame = self.nativeMediaContainer.bounds;
        mediaView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [self.nativeMediaContainer addSubview:mediaView];
        return;
    }

    // 图片素材从data.imageList取得url，使用项目的图片组件加载到nativeImageView。
}

- (void)OSETNativeAdRendererDidClose:(OSETNativeAdRenderer *)renderer {
    if (renderer == self.nativeRenderer) [self clearNativeDataAdView];
}

- (void)clearNativeDataAdView {
    [self.nativeRenderer unregisterDataObject];
    self.nativeRenderer = nil;
    self.nativeImageView.image = nil;
    self.nativeContainer.hidden = YES;
}
```

视频使用Renderer的 `mediaView`，支持 `play`、`pause`、`stop`、`muteEnable:`。模板视频事件 `nativeExpressAd:videoEvent:duration:position:error:` 和自渲染事件 `OSETNativeAdRenderer:videoEvent:duration:position:error:` 的时长、进度均为毫秒。列表复用或广告撤下时先调用 `unregisterDataObject`；自渲染注册使用加载回调返回的素材。

### 3.6 外部聚合竞价结果回传

广告加载完成后，在主线程回传外部竞价结果。价格为原始整数eCPM，单位分；同一次竞价按实际胜负选择一种回传。

`secondPrice` 是第一位竞败方的报价（二价），单位分；取不到时传0，不使用竞胜价替代。

竞胜时（`ad` 为本次已加载的 `OSETBaseAd` 实例）：

```objectivec
[ad reportBiddingWinWithInfo:@{OSETBiddingInfoBiddingPriceKey: @100,
                              @"secondPrice": @90}];
```

竞败时：

```objectivec
[ad reportBiddingLossWithInfo:@{OSETBiddingInfoLossReasonKey: @(OSETBiddingFailureReasonLowBid),
                               OSETBiddingInfoBiddingNetworkKey: @"外部胜者渠道",
                               OSETBiddingInfoBiddingPriceKey: @100,
                               OSETBiddingInfoWinPriceKey: @100}];
```

竞败原因使用 `OSETBiddingFailureReason` 的1～5协议码，非法值按Other=5处理。多视图模板对具体 `OSETBaseView` 回传；方法返回不代表远端已收到。

## 4. 第三方聚合自定义ADN适配器

将奇点作为第三方聚合平台的自定义广告网络接入。业务侧初始化所选聚合平台、使用平台广告位加载广告；奇点SDK由适配器按后台配置初始化。

### 4.1 安装适配器

每个App target按所用平台选择一套适配器：

| 平台 | 适配器仓库／Pod名称 | 聚合SDK依赖 |
| --- | --- | --- |
| GroMore Beta | [AdsetToGMAdapter](https://github.com/OSETSDK/AdsetToGMAdapter) | `Ads-CN-Beta/BUAdSDK`、`Ads-CN-Beta/CSJMediation` |
| 穿山甲／GroMore正式版 | [AdsetToCSJAdapter](https://github.com/OSETSDK/AdsetToCSJAdapter) | `Ads-CN/BUAdSDK`、`Ads-CN/CSJMediation` |
| TopOn | [AdsetToTopOnAdapter](https://github.com/OSETSDK/AdsetToTopOnAdapter) | `TPNiOS` |
| Taku | [AdsetToTakuAdapter](https://github.com/OSETSDK/AdsetToTakuAdapter) | `AnyThinkiOS` |
| ToBid正式版 | [AdsetToBidAdapter](https://github.com/OSETSDK/AdsetToBidAdapter) | `ToBid-iOS` |
| ToBid RC | [AdsetToBidRCAdapter](https://github.com/OSETSDK/AdsetToBidRCAdapter) | `ToBid-iOS-RC` |
| ToBid Beta | [AdsetToBidBetaAdapter](https://github.com/OSETSDK/AdsetToBidBetaAdapter) | `ToBid-iOS-Beta` |

在原Podfile保留Adset的Specs源，补充 `source 'https://cdn.cocoapods.org/'`。以ToBid正式版为例，在App target中添加：

```ruby
pod 'Adset', '>= 8.0.0.0', :source => 'https://github.com/OSETSDK/Adset.git'
pod 'AdsetToBidAdapter',
    :git => 'https://github.com/OSETSDK/AdsetToBidAdapter.git',
    :tag => '<适配器版本号>'
```

SDK 最低使用正式版 `8.0.0.0`，适配器版本号填写已发布版本；其他平台将适配器Pod名称及仓库地址替换为表中对应项，聚合SDK由适配器的依赖声明引入。TopOn／Taku、GroMore Beta／正式版、ToBid正式版／RC／Beta各组内含同名类，不要在同一target混装。

TopOn使用 `TPNiOS 6.6.11` 时，另按其初始化要求添加：

```ruby
pod 'TPNMediationAdxSmartdigimktAdapter', '6.5.85.2.1'
```

### 4.2 iOS适配类名

在平台后台的 **iOS** 自定义适配类配置中填写以下名称，不加 `.h` 或 `.m` 后缀：

| 用途 | GroMore／CSJ | TopOn／Taku | ToBid（正式／RC／Beta） |
| --- | --- | --- | --- |
| 初始化 | `OSETCustomerGmInitAdapter` | `OSETCustomInitAdapter` | `OSETCustomToBidInitAdapter` |
| 开屏 | `OSETCustomerGmSplashAdapter` | `OSETCustomerToSplashAdapter` | `OSETCustomToBidSplashAdapter` |
| 插屏 | `OSETCustomerGmInterstitialAdapter` | `OSETCustomerToInterstitialAdapter` | `OSETCustomToBidInterstitialAdapter` |
| 激励视频 | `OSETCustomerGmRewardAdapter` | `OSETCustomerToRewardAdapter` | `OSETCustomToBidRewardAdapter` |
| Banner | `OSETCustomerGmBannerAdapter` | `OSETCustomerToBannerAdapter` | `OSETCustomToBidBannerAdapter` |
| 信息流 | `OSETCustomerGmNativeAdapter` | `OSETCustomerToNativeAdapter` | `OSETCustomToBidNativeAdapter` |

App ID填写奇点后台分配的应用ID，广告位ID填写对应格式的奇点广告位。聚合平台自身的App ID／App Key仍用于初始化该平台；奇点初始化只需要奇点App ID。

### 4.3 GroMore／CSJ后台配置

1. 在应用中添加自定义广告网络“奇点”，填写上表iOS类名。
2. 添加对应格式的广告源，应用ID填写奇点App ID，代码位ID填写奇点广告位ID。
3. 信息流渲染模式与奇点广告位类型保持一致：使用平台的模板／自渲染配置，加载参数 `BUMAdLoadingParamExpressAdType=2` 为自渲染，0、1或未提供时为模板。

### 4.4 TopOn／Taku后台配置

1. 创建自定义广告平台“奇点”，填写上表iOS类名。
2. 配置应用参数 `app_id`，值为奇点App ID；配置广告源参数 `slot_id`，值为奇点广告位ID（兼容旧参数 `unit_id`）。
3. 在聚合广告位中添加奇点广告源。信息流在广告源参数中设置 `isExpressAd`：true为模板，false或不填为自渲染。

模板信息流广告源参数示例：

```json
{"slot_id":"奇点模板广告位ID","isExpressAd":true}
```

### 4.5 ToBid后台配置

1. 在广告网络管理中创建自定义广告网络“奇点”，填写上表iOS类名。
2. 在渠道初始化参数extra中配置 `appId`，值为奇点App ID（兼容 `app_id`，优先使用非空 `appId`）。
3. 在聚合广告位中添加奇点广告源，代码位ID填写奇点广告位ID。信息流广告源的自定义参数设置 `isExpressAd`：true为模板，false或不填为自渲染。

后台配置完成后，使用ToBid自身的广告加载与展示接口。模板和自渲染广告位分别配置对应类型的奇点广告位ID。

## 5. 联调与排障

- 确认媒体ID、Bundle ID和广告位类型与后台匹配。正式、测试环境使用各自配套的媒体ID和广告位，不能混用；联调配置由交付方提供。
- 区分初始化、广告加载、渲染、播放和缓存错误。排障时记录 SDK 版本、广告位、请求时间、`NSError.domain`、`code`、`localizedDescription` 及可用的底层错误。

### 5.1 常见错误码

下表适用于 `OSETErrorDomain`；其他domain按渠道或系统错误处理，同时记录 `NSUnderlyingErrorKey`。

| 错误码 | 含义 | 优先排查 |
| --- | --- | --- |
| 200001 | 媒体 App ID 缺失或无效 | 检查初始化传入的媒体 ID。 |
| 200002 | SDK 或渠道初始化失败 | 检查初始化回调、账号配置及配置接口是否返回可用数据。 |
| 200003 | 广告位无效 | 检查广告位 ID、所属媒体和广告格式是否与后台配置一致。 |
| 200004 | 广告位没有可用渠道 | 检查后台渠道配置及对应适配器是否已集成和注册。 |
| 200005 | 渠道请求失败 | 查看底层错误，区分网络传输、HTTP 状态和服务端业务失败。 |
| 200006 | 调用参数无效 | 检查必填参数、服务端验奖所需userId及checkString，以及展示窗口或控制器是否有效。 |
| 200007 | 请求前检测到网络不可用 | 确认设备联网并能访问广告接口。 |
| 200008 | 没有可用广告 | 偶发可能是无填充。持续出现时检查广告位投放状态和渠道配置。 |
| 200009 | 素材响应解析失败 | 保留请求时间和底层解析错误，核对素材响应是否符合协议。 |
| 200010 | 渠道加载器不可用 | 检查目标渠道及对应格式的加载实现是否随包交付。 |
| 200011 | SDK 内部处理失败 | 记录 SDK 版本、请求阶段和底层错误，联系接入支持。 |
| 200012 | 广告渲染或展示启动失败 | 检查视图能否挂载、展示时机是否正确，以及广告是否已展示过。 |
| 200013 | 广告资源处理失败 | 检查图片或视频下载、解码及播放错误。 |
| 200014 | 广告未就绪 | 等待加载成功。广告过期时重新加载。 |
| 200015 | 广告超时 | 检查整轮加载是否到期且无胜者，或开屏素材请求是否超时。其他格式的素材 HTTP 超时归 200005。 |
