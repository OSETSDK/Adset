# Adset iOS 8.0.0.0

## CocoaPods

```ruby
source 'https://github.com/OSETSDK/AdsetSpecs.git'
platform :ios, '13.0'
use_frameworks! :linkage => :static

target 'YourApp' do
  pod 'AdSet', '8.0.0.0', :source => 'https://github.com/OSETSDK/AdsetSpecs.git'
end
```

用 `pod install --repo-update` 安装并打开工作区。Objective-C 使用 `#import <OSETSDK/OSETSDK.h>`，Swift 使用 `import OSETSDK`。保留宿主的 `-ObjC` 链接选项。

从 `Adset` 迁移时，把 Podfile 中的主 Pod 改为 `AdSet`。已锁定适配器的项目也要把用到的适配器更新到 `8.0.0.0.1`，例如执行 `pod update AdSetQDIAdapter AdSetQDGAdapter --repo-update`。安装后可在 `Podfile.lock` 的 `SPEC REPOS` 中确认 `AdSet` 来自 `OSETSDK/AdsetSpecs`。

主 SDK 包含奇点自有渠道。按需添加独立的渠道 Pod。这些渠道均以静态 XCFramework 提供，由 CocoaPods 安装配套的厂商 SDK。

| 可选渠道 Pod | 厂商 Pod | 最低版本 |
| --- | --- | --- |
| AdSetQDBAdapter | AdSetQDBAdSDK | 8.1.0.1 |
| AdSetQDCAdapter | AdSetQDCAdSDK | 7.7.4.32 |
| AdSetQDFAdapter | AdSetQDFAdSDK | 1.1.41.0 |
| AdSetQDIAdapter | AdSetQDIAdSDK | 6.5.91 |
| AdSetQDLAdapter | AdSetQDLAdSDK | 1.9.5.1 |
| AdSetQDGAdapter（优优互联） | AdSetQDGAdCore | 202.4.0.2 |

优优互联适配器精确依赖 AdSet 8.0.0.0。接入时在宿主 target 中添加 `pod 'AdSetQDGAdapter', '8.0.0.0.1'`。Banner 使用自渲染信息流广告位，最小尺寸为 320 × 70 pt。

接入海量 2 时，在同一个 target 中添加以下两行。适配器通过 `-ObjC` 自动注册，只需导入主 SDK。Banner 使用自渲染信息流广告位，最小尺寸为 320 × 70 pt。

```ruby
pod 'AdSet', '8.0.0.0'
pod 'AdSetQDLAdapter', '8.0.0.0.1'
```

AdSetQDBAdSDK 8.1.0.1 支持 arm64 真机和 x86_64 模拟器。AdSetQDCAdSDK 7.7.4.32 需要 LLVM profile 运行库，适配器 Pod 已声明对应链接参数。

## 通过其他聚合平台接入

七个适配器均以源码提供。同一平台的不同版本只能选择一个。按对应平台文档配置自定义广告源。

- ToBid [正式版](Mediations/AdsetToBidAdapter/README.md)、[Beta](Mediations/AdsetToBidBetaAdapter/README.md)、[RC](Mediations/AdsetToBidRCAdapter/README.md)
- GroMore [Ads-CN](Mediations/AdsetToCSJAdapter/README.md)、[Ads-CN-Beta](Mediations/AdsetToGMAdapter/README.md)
- [Taku](Mediations/AdsetToTakuAdapter/README.md)、[TopOn](Mediations/AdsetToTopOnAdapter/README.md)

## 单独集成主 SDK

Swift Package Manager 使用本仓库的 `Adset` 产品，标签 `8.0.0` 对应 SDK `8.0.0.0`。手动集成时添加 [OSETSDK.xcframework](SPM/Artifacts/OSETSDK.xcframework)，选择 Do Not Embed，并将 [OSETSDK.bundle](Sources/AdsetResources/Resources/OSETSDK.bundle) 加入宿主资源。系统库参考 [Podspec](AdSet.podspec.json)。同一应用仅选一种方式集成主 SDK。
