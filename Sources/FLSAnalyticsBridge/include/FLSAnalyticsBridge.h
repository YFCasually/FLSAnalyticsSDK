#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
/// 全局 SDK 的桥接入口，创建对象不会启动采集。
@interface FLSAnalyticsBridge : NSObject
@property (nonatomic, readonly) BOOL started;
/// 在显式启动时配置采集选项，重复启动由 Swift 公开层校验。
- (BOOL)startWithAppID:(NSString *)appID
              channel:(NSString *)channel
              appName:(nullable NSString *)appName
                debug:(BOOL)debug
     autoTrackEnabled:(BOOL)autoTrackEnabled
        launchOptions:(nullable NSDictionary *)launchOptions;
/// nil 表示登出，相同身份重复设置返回成功；通过厂商全局身份接口更新。
- (BOOL)setUserID:(nullable NSString *)userID;
/// 设置厂商用户属性；仅在 SDK 启动后调用，返回值表示桥接层已提交调用。
- (BOOL)profileSet:(NSDictionary<NSString *, id> *)properties;
/// 返回厂商 eventV3 的接收结果，不代表服务器已收到。
- (BOOL)eventWithName:(NSString *)name properties:(nullable NSDictionary<NSString *, id> *)properties;
/// 仅 DEBUG 且启动时 debug=true 时可展示，window 可传 nil。
- (BOOL)showDebugToolsInWindow:(nullable UIWindow *)window;
@end
NS_ASSUME_NONNULL_END
