import Foundation
@_exported import OSETSDK

/// SwiftPM 分发的 SDK 资源定位入口。
public enum AdsetPackageResources {
    public static var sdkBundle: Bundle? {
        guard let url = Bundle.module.url(forResource: "OSETSDK", withExtension: "bundle") else { return nil }
        return Bundle(url: url)
    }
}
