# Adset iOS 接入示例

一个 Objective-C 应用，使用 CocoaPods 接入 Adset。示例应用「奇点广告」的默认 Bundle ID 为 `adset.demo`，最低支持 iOS 17.0。Adset SDK 最低支持 iOS 13.0。

## 运行

```sh
cd adsetDemo
pod install --repo-update
open adsetDemo.xcworkspace
```

1. 在 Xcode 中选择 `adsetDemo`。真机运行时，设置自己的签名团队和与媒体应用匹配的 Bundle ID。
2. 首页已填入公开示例 App ID，点击「初始化 SDK」。
3. 选择广告类型，确认页面预填的广告位 ID，点击「加载并展示」。激励视频还需填写业务用户 ID。

示例 App ID 和广告位集中在 [HomeViewController.m](adsetDemo/adsetDemo/HomeViewController.m)。改用自己的媒体 App ID 初始化时，广告位输入框会留空，请填写该媒体下对应类型的广告位 ID。

[Podfile](adsetDemo/Podfile) 只引入主 SDK `Adset`。示例页面通过 `#import <OSETSDK/OSETSDK.h>` 使用 SDK。

为兼容 Xcode 27，示例的 Podfile 让 CocoaPods 生成的 Adset 集成目标继承示例工程的部署版本。SDK 二进制仍支持 iOS 13.0。

## 从哪里读代码

[首页](adsetDemo/adsetDemo/HomeViewController.m) 演示初始化。每个广告页面从 `loadAdWithSlotID:` 开始，持有广告对象，并通过代理接收结果。

| 广告类型 | 示例重点 |
| --- | --- |
| [开屏](adsetDemo/adsetDemo/SplashViewController.m) | 使用当前窗口和独立底部品牌视图 |
| [Banner](adsetDemo/adsetDemo/BannerViewController.m) | 将回调返回的视图放入容器，关闭后移除 |
| [插屏](adsetDemo/adsetDemo/InterstitialViewController.m) | 加载成功后检查有效性并展示 |
| [激励视频](adsetDemo/adsetDemo/RewardViewController.m) | 传入用户 ID，在奖励回调中读取验奖结果 |
| [模板信息流](adsetDemo/adsetDemo/TemplateViewController.m) | 按模板视图的实际高度布局 |
| [自渲染信息流](adsetDemo/adsetDemo/NativeViewController.m) | 布局图文或视频，注册点击区和关闭按钮，移除时解绑 |

接入自己的应用时，请在完成必要的隐私告知和授权后初始化。示例关闭定位采集，未主动申请跟踪授权。激励视频只显示验奖结果，业务发奖时应核验订单并防止重复发放。
