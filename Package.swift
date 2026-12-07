// swift-tools-version: 5.9
import PackageDescription

// 固定官方 6.17.15，真机使用 arm64，模拟器使用官方 arm64 / x86_64 切片。
let package = Package(
    name: "FLSAnalyticsSDK",
    platforms: [.iOS(.v17)],
    products: [.library(name: "FLSAnalyticsSDK", targets: ["FLSAnalyticsSDK"])],
    targets: [
        .binaryTarget(name: "RangersAppLog", url: "https://github.com/YFCasually/FLSAnalyticsSDK/releases/download/v0.1.0/RangersAppLog.zip", checksum: "013c5b9f1dad7e0c6e316c6d089de5a0a7928d87d44d654830d5de88ee41641c"),
        .binaryTarget(name: "VolcEngineEncryptor", url: "https://github.com/YFCasually/FLSAnalyticsSDK/releases/download/v0.1.0/VolcEngineEncryptor.zip", checksum: "d90e6b808679c5bb5d12c6b95f3f06b742a993ed8bc0873d73ec6e2c20741120"),
        .target(
            name: "FLSAnalyticsBridge",
            dependencies: ["RangersAppLog", "VolcEngineEncryptor"],
            cSettings: [.define("DEBUG", .when(configuration: .debug))],
            linkerSettings: [
                .linkedLibrary("z"), .linkedLibrary("sqlite3"), .linkedLibrary("c++"),
                .linkedFramework("UIKit"), .linkedFramework("Foundation"),
                .linkedFramework("CoreGraphics"), .linkedFramework("CoreFoundation"),
                .linkedFramework("Security"), .linkedFramework("CoreTelephony"),
                .linkedFramework("SystemConfiguration"), .linkedFramework("WebKit"),
                .linkedFramework("JavaScriptCore")
                // 官方分类、CN 和 VOLC 的注册对象必须保留至最终可执行文件。
            ]
        ),
        .target(
            name: "FLSAnalyticsSDK", dependencies: ["FLSAnalyticsBridge"],
            resources: [.copy("Resources/RangersAppLog.bundle"),
                        .copy("Resources/RangersAppLogDevTools.bundle")]
        )
    ]
)
