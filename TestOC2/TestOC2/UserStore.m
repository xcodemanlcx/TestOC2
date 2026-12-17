//
//  UserStore.m
//  TestOC2
//

#import "UserStore.h"

NSString * const LCXUserDidChangeNotification = @"LCXUserDidChangeNotification";

static NSString * const kRegisteredUsersKey = @"LCXRegisteredUsers";   // 手机号 -> 密码
static NSString * const kCurrentUserKey     = @"LCXCurrentUserPhone";
static NSString * const kGuestModeKey       = @"LCXGuestMode";

@implementation UserStore {
    NSString *_currentUserPhone;
    BOOL _guestMode;
}

+ (instancetype)sharedStore {
    static UserStore *store = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        store = [[UserStore alloc] init];
    });
    return store;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        [self seedDemoAccountIfNeeded];
        _currentUserPhone = [[NSUserDefaults standardUserDefaults] stringForKey:kCurrentUserKey];
        _guestMode = [[NSUserDefaults standardUserDefaults] boolForKey:kGuestModeKey];
    }
    return self;
}

/// 首次运行时内置一个演示账号，方便体验
- (void)seedDemoAccountIfNeeded {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSMutableDictionary *users = [[defaults dictionaryForKey:kRegisteredUsersKey] mutableCopy];
    if (!users) {
        users = [NSMutableDictionary dictionary];
    }
    if (users.count == 0) {
        users[@"13800000000"] = @"123456";
        [defaults setObject:users forKey:kRegisteredUsersKey];
    }
}

#pragma mark - 状态

- (BOOL)isLoggedIn {
    return _currentUserPhone.length > 0;
}

- (NSString *)currentUserPhone {
    return _currentUserPhone;
}

- (BOOL)guestMode {
    return _guestMode;
}

- (void)skipLogin {
    _guestMode = YES;
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:kGuestModeKey];
    [[NSNotificationCenter defaultCenter] postNotificationName:LCXUserDidChangeNotification object:nil];
}

#pragma mark - 登录 / 注册

- (BOOL)registerPhone:(NSString *)phone password:(NSString *)password error:(NSString **)error {
    if (![UserStore isValidPhone:phone]) {
        if (error) { *error = @"请输入正确的 11 位手机号"; }
        return NO;
    }
    if (password.length < 6) {
        if (error) { *error = @"密码至少需要 6 位"; }
        return NO;
    }

    NSMutableDictionary *users = [[[NSUserDefaults standardUserDefaults] dictionaryForKey:kRegisteredUsersKey] mutableCopy] ?: [NSMutableDictionary dictionary];
    if (users[phone]) {
        if (error) { *error = @"该手机号已注册，请直接登录"; }
        return NO;
    }

    users[phone] = password;
    [[NSUserDefaults standardUserDefaults] setObject:users forKey:kRegisteredUsersKey];

    // 注册成功后自动登录
    [self setCurrentUserAndNotify:phone];
    return YES;
}

- (BOOL)loginPhone:(NSString *)phone password:(NSString *)password error:(NSString **)error {
    if (![UserStore isValidPhone:phone]) {
        if (error) { *error = @"请输入正确的 11 位手机号"; }
        return NO;
    }
    if (password.length == 0) {
        if (error) { *error = @"请输入密码"; }
        return NO;
    }

    NSDictionary *users = [[NSUserDefaults standardUserDefaults] dictionaryForKey:kRegisteredUsersKey];
    NSString *savedPassword = users[phone];
    if (!savedPassword) {
        if (error) { *error = @"账号不存在，请先注册"; }
        return NO;
    }
    if (![savedPassword isEqualToString:password]) {
        if (error) { *error = @"密码错误，请重试"; }
        return NO;
    }

    [self setCurrentUserAndNotify:phone];
    return YES;
}

- (void)logout {
    [self setCurrentUserAndNotify:nil];
}

- (void)setCurrentUserAndNotify:(NSString *)phone {
    _currentUserPhone = [phone copy];
    // 正式登录 / 退出都结束游客模式
    _guestMode = NO;
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults removeObjectForKey:kGuestModeKey];
    if (phone) {
        [defaults setObject:phone forKey:kCurrentUserKey];
    } else {
        [defaults removeObjectForKey:kCurrentUserKey];
    }
    [[NSNotificationCenter defaultCenter] postNotificationName:LCXUserDidChangeNotification object:nil];
}

#pragma mark - 工具

+ (BOOL)isValidPhone:(NSString *)phone {
    if (phone.length != 11 || ![phone hasPrefix:@"1"]) {
        return NO;
    }
    NSCharacterSet *nonDigits = [[NSCharacterSet decimalDigitCharacterSet] invertedSet];
    return [phone rangeOfCharacterFromSet:nonDigits].location == NSNotFound;
}

+ (NSString *)maskedPhone:(NSString *)phone {
    if (phone.length != 11) {
        return phone ?: @"";
    }
    return [NSString stringWithFormat:@"%@****%@",
            [phone substringToIndex:3],
            [phone substringFromIndex:7]];
}

@end