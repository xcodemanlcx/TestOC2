//
//  UserStore.h
//  TestOC2
//
//  用户账号管理（演示：本地 NSUserDefaults 持久化，非真实服务端）
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// 登录状态变化通知（登录成功 / 注册成功 / 退出登录都会发送）
extern NSString * const LCXUserDidChangeNotification;

@interface UserStore : NSObject

+ (instancetype)sharedStore;

/// 当前登录用户手机号，未登录为 nil
@property (nonatomic, copy, readonly, nullable) NSString *currentUserPhone;
@property (nonatomic, assign, readonly, getter=isLoggedIn) BOOL loggedIn;

/// 游客模式：跳过登录直接使用（未登录但可进入主界面）
@property (nonatomic, assign, readonly) BOOL guestMode;

/// 跳过登录，进入游客模式（会发送 LCXUserDidChangeNotification）
- (void)skipLogin;

/// 注册。成功返回 YES；失败返回 NO 并通过 error 输出中文提示
- (BOOL)registerPhone:(NSString *)phone password:(NSString *)password error:(NSString * _Nullable * _Nullable)error;

/// 登录。成功返回 YES；失败返回 NO 并通过 error 输出中文提示
- (BOOL)loginPhone:(NSString *)phone password:(NSString *)password error:(NSString * _Nullable * _Nullable)error;

/// 退出登录（会发送 LCXUserDidChangeNotification）
- (void)logout;

/// 手机号脱敏：13800138000 -> 138****8000
+ (NSString *)maskedPhone:(NSString *)phone;

/// 手机号格式校验：11 位、1 开头
+ (BOOL)isValidPhone:(NSString *)phone;

@end

NS_ASSUME_NONNULL_END