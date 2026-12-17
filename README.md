# FLSAnalyticsSDK

基于 RangersAppLog 6.17.15 的 iOS 17+ Swift 封装，保留迁移前的厂商版本和调用行为。

通过远端 Swift Package Manager 接入本仓库，链接 `FLSAnalyticsSDK` 产品，`import FLSAnalyticsSDK` 后在主线程通过 `FLSAnalyticsSDK.shared` 操作。首次启动须在隐私授权后显式调用 `start(appID:channel:debug:appName:autoTrackEnabled:launchOptions:)`，随后使用 `setUserID`、`profileSet`、`event` 和 `showDebugTools`。`profileSet` 与 `event` 均须在启动后调用；其返回值只表示调用已交给本地 SDK，不代表服务端已收到。

`autoTrackEnabled` 默认为 `false`。宿主可传入 `true`，配合 DataFinder 配置开启原生页面和点击自动采集。预置启动与退出事件独立开启，H5 全埋点关闭。

宿主应用必须在 Other Linker Flags 保留 `$(inherited) -ObjC`。包本身不声明 unsafeFlags，允许作为远端依赖使用。DEBUG 条件只控制封装层调试入口，厂商原有日志行为保持不变。

## 资源复制

SPM 将两套厂商资源构建至 `$(BUILT_PRODUCTS_DIR)/FLSAnalyticsSDK_FLSAnalyticsSDK.bundle`。厂商 DevTools 使用主应用 bundle 查找资源，宿主须在资源阶段之后，把该构建产物内的 `RangersAppLog.bundle` 和 `RangersAppLogDevTools.bundle` 复制到 `$(TARGET_BUILD_DIR)/$(UNLOCALIZED_RESOURCES_FOLDER_PATH)`，并声明构建脚本输入/输出。不得读取本机源码路径。`Scripts/copy-resources.sh` 提供相同复制步骤。

## 二进制与来源

二进制不进入 Git 历史；Package.swift 使用 v0.1.0 Release 附件固定地址和 SHA-256。附件根目录直接包含对应 XCFramework。Vendor 仅为本机保留的原始输入，不参与远端解析。厂商模块名保持 RangersAppLog、VolcEngineEncryptor，桥接模块为 FLSAnalyticsBridge。

原始包及官方来源、SHA-256、封装步骤见 `Provenance/source.json`、`Provenance/migration.json`，许可见 `Licenses/`。沿用官方发布包附带的 Rangers MIT 许可文本；官方 podspec 的 Copyright 标记也保留于来源记录。迁移前的历史验证记录仅留在本机归档，不随包发布；远端包解析、构建和真实服务验收须分别记录。`Provenance/SHA256SUMS` 校验当前仓库源码与资源，`Provenance/legacy-SHA256SUMS.txt` 保留迁移前路径的历史清单；二进制附件校验值以 Package.swift 及 migration.json 为准。
