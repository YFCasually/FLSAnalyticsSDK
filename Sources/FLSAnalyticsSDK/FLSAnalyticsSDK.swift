import Foundation
import UIKit
import FLSAnalyticsBridge

/// 官方 6.17.15 的全局封装，进程内唯一入口，所有调用在主线程串行执行。
@MainActor
public final class FLSAnalyticsSDK {
    /// 可供父服务区分配置错误、启动顺序和厂商拒绝调用。
    public enum SDKError: Error {
        case invalidConfiguration
        case alreadyStartedWithDifferentConfiguration
        case notStarted
        case vendorRejected
        case invalidEvent
        case debugUnavailable
    }

    public static let shared = FLSAnalyticsSDK()
    public static let version = "6.17.15"
    private let bridge = FLSAnalyticsBridge()
    private var configuration: (appID: String, channel: String, debug: Bool, appName: String?, autoTrackEnabled: Bool)?

    /// 只创建桥接对象。导入模块、构造对象均不会创建或启动官方 tracker。
    private init() {}

    /// 表示全局 SDK 已完成启动，不代表网络注册或上传已成功。
    public var isStarted: Bool { bridge.started }

    /// 用户授权采集后显式调用。appName 可选，nil 时不设置厂商 appName。
    /// autoTrackEnabled 控制原生全埋点，预置启动与退出事件由 SDK 独立采集。
    /// 同配置重复调用幂等，改变配置须重启应用。启动参数只在首次启动传入。
    public func start(appID: String, channel: String, debug: Bool = false, appName: String? = nil,
                      autoTrackEnabled: Bool = false,
                      launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) throws {
        guard !appID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !channel.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw SDKError.invalidConfiguration
        }
        let requested = (appID, channel, debug, appName, autoTrackEnabled)
        if let previous = configuration {
            guard previous == requested else {
                throw SDKError.alreadyStartedWithDifferentConfiguration
            }
            return
        }
        guard bridge.start(withAppID: appID, channel: channel, appName: appName,
                           debug: debug, autoTrackEnabled: autoTrackEnabled, launchOptions: launchOptions) else {
            throw SDKError.vendorRejected
        }
        configuration = requested
    }

    /// nil 清除用户标识；相同身份重复设置幂等，启动前调用抛出 notStarted。
    public func setUserID(_ userID: String?) throws {
        guard isStarted else { throw SDKError.notStarted }
        guard bridge.setUserID(userID) else { throw SDKError.vendorRejected }
    }

    /// 设置用户级属性；调用仅表示已交给本地 SDK，不代表服务端已收到。
    @discardableResult
    public func profileSet(_ properties: [String: Any]) throws -> Bool {
        guard isStarted else { throw SDKError.notStarted }
        guard JSONSerialization.isValidJSONObject(properties) else { throw SDKError.invalidEvent }
        return bridge.profileSet(properties)
    }

    /// 上报到本进程启动时配置的 AppID。properties 必须能表示为 JSON 对象。
    @discardableResult
    public func event(name: String, properties: [String: Any]? = nil) throws -> Bool {
        guard isStarted else { throw SDKError.notStarted }
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              properties.map(JSONSerialization.isValidJSONObject) ?? true else {
            throw SDKError.invalidEvent
        }
        return bridge.event(withName: name, properties: properties)
    }

    /// DEBUG 且 start(debug: true) 后展示官方悬浮入口，建议传入当前 Scene 的 window。
    /// 调试面板始终观察全局 tracker，并绑定首页业务窗口。
    public func showDebugTools(in window: UIWindow? = nil) throws {
        guard isStarted else { throw SDKError.notStarted }
        guard bridge.showDebugTools(in: window) else { throw SDKError.debugUnavailable }
    }
}
