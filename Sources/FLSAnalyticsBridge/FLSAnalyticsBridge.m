#import "FLSAnalyticsBridge.h"
@import RangersAppLog;
@interface FLSAnalyticsBridge ()
@property (nonatomic) BOOL debugEnabled;
@property (nonatomic) BOOL sdkStarted;
@end

@implementation FLSAnalyticsBridge
// 启动前不读取 sharedTrack，避免访问全局实例影响首次配置。
- (BOOL)started { return self.sdkStarted; }

- (BOOL)startWithAppID:(NSString *)appID channel:(NSString *)channel appName:(NSString *)appName
                debug:(BOOL)debug autoTrackEnabled:(BOOL)autoTrackEnabled launchOptions:(NSDictionary *)launchOptions {
    if (self.started) return [[BDAutoTrack sharedTrack].appID isEqualToString:appID];
    BDAutoTrackConfig *config = [BDAutoTrackConfig configWithAppID:appID launchOptions:launchOptions];
    config.channel = channel;
    if (appName) config.appName = appName;
    config.serviceVendor = BDAutoTrackServiceVendorCN;
    // 启动前设置原生全埋点开关，预置启动和退出事件由独立开关控制。
    config.trackEventEnabled = YES;
    config.autoTrackEnabled = autoTrackEnabled;
    config.launchTerminateEnable = YES;
    // 自动激活负责设备注册后的激活请求，与全埋点和预置启动事件独立。
    // SDK 仅在应用隐私授权后启动，保留官方默认自动激活，避免注册后停在未激活状态。
    config.autoActiveUser = YES;
    config.logger = nil;
    // 所有构建均加密、关闭 H5 全埋点并输出厂商诊断，调试面板仅在 Debug 可用。
    config.logNeedEncrypt = YES;
    config.H5AutoTrackEnabled = NO;
    config.showDebugLog = YES;
#if DEBUG
    self.debugEnabled = debug;
    config.devToolsEnabled = debug;
#else
    config.devToolsEnabled = NO;
#endif
    // 必须先监听再全局启动，缓存恢复通知可能在启动调用内同步到达。
    [FLSAnalyticsBridge observeRegistrationDiagnostics];
    [BDAutoTrack startTrackWithConfig:config];
    self.sdkStarted = [BDAutoTrack sharedTrack].started;
    return self.started;
}

- (BOOL)setUserID:(NSString *)userID {
    if (!self.started) return NO;
    // 6.17.15 的返回值表示身份是否发生变化，相同身份（包括双方均为空）返回 NO。
    // 包装层约定返回同步是否成功，因此重复设置应视为成功，不触发注册，也不误报失败。
    NSString *currentUserID = [BDAutoTrack sharedTrack].userUniqueID;
    if ([currentUserID isEqualToString:userID] || (currentUserID.length == 0 && userID.length == 0)) {
        return YES;
    }
    return [BDAutoTrack setCurrentUserUniqueID:userID];
}

- (BOOL)profileSet:(NSDictionary<NSString *,id> *)properties {
    if (!self.started || !properties) return NO;
    // Ranger SDK 的 profileSet 为 void 接口；此返回值仅确认调用已提交给已启动的 SDK。
    [[BDAutoTrack sharedTrack] profileSet:properties];
    return YES;
}

/// 官方通知可能来自 SDK 工作线程，只输出无身份、无事件参数的中文阶段日志。
/// 监听生命周期与 SDK 一致，为进程级。失败通知不带 AppID，不能归属到某个环境。
+ (void)observeRegistrationDiagnostics {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSNotificationCenter *center = NSNotificationCenter.defaultCenter;
        [center addObserverForName:BDAutoTrackNotificationRegisterSuccess object:nil queue:nil
                       usingBlock:^(NSNotification *notification) {
            BOOL fromServer = [notification.userInfo[kBDAutoTrackNotificationDataSource]
                              isEqual:BDAutoTrackNotificationDataSourceServer];
            NSLog(@"[埋点] %@", fromServer ? @"SDK 服务端注册成功，等待激活结果"
                                         : @"SDK 已恢复本地注册缓存，等待服务端注册结果");
        }];
        [center addObserverForName:BDAutoTrackNotificationActiveSuccess object:nil queue:nil
                       usingBlock:^(NSNotification *notification) {
            NSLog(@"[埋点] SDK 激活成功");
        }];
        [center addObserverForName:BDAutoTrackNotificationRegisterFailure object:nil queue:nil
                       usingBlock:^(NSNotification *notification) {
            NSNumber *remaining = notification.userInfo[@"remainingRetry"];
            if ([remaining isKindOfClass:NSNumber.class]) {
                NSLog(@"[埋点] SDK 注册请求失败（全局通知），剩余重试次数：%ld", (long)remaining.integerValue);
            } else {
                NSLog(@"[埋点] SDK 注册请求失败（全局通知）");
            }
        }];
    });
}

- (BOOL)eventWithName:(NSString *)name properties:(NSDictionary<NSString *,id> *)properties {
    if (!self.started) return NO;
    return [BDAutoTrack eventV3:name params:properties];
}

- (BOOL)showDebugToolsInWindow:(UIWindow *)window {
#if DEBUG
    if (!self.started || !self.debugEnabled) return NO;
    if (window) [BDAutoTrackDevTools setCustomWindow:window];
    [BDAutoTrackDevTools install:[BDAutoTrack sharedTrack]];
    [BDAutoTrackDevTools showFloatingEntryButton];
    return YES;
#else
    return NO;
#endif
}
@end
