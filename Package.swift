// swift-tools-version:5.3
import PackageDescription

let package = Package(
    name: "Adset",
    platforms: [.iOS("13.0")],
    products: [.library(name: "Adset", targets: ["AdsetResources"])],
    targets: [
        .binaryTarget(name: "Adset", path: "SPM/Artifacts/Adset.xcframework"),
        .target(
            name: "AdsetResources",
            dependencies: ["Adset"],
            path: "Sources/AdsetResources",
            resources: [.copy("Resources/OSETSDK.bundle")],
            linkerSettings: [
                .linkedFramework("Foundation"),
                .linkedFramework("UIKit"),
                .linkedFramework("WebKit"),
                .linkedFramework("AVFoundation"),
                .linkedFramework("CoreMotion"),
                .linkedFramework("CoreLocation"),
                .linkedFramework("CoreTelephony"),
                .linkedFramework("CoreGraphics"),
                .linkedFramework("CoreFoundation"),
                .linkedFramework("QuartzCore"),
                .linkedFramework("ImageIO"),
                .linkedFramework("SystemConfiguration"),
                .linkedFramework("AdSupport"),
                .linkedFramework("Security"),
                .linkedFramework("StoreKit"),
                .linkedFramework("Network"),
                .linkedFramework("CFNetwork"),
                .linkedFramework("AppTrackingTransparency"),
                .linkedLibrary("sqlite3"),
                .linkedLibrary("z")
            ]
        )
    ]
)
