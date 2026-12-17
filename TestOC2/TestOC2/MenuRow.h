//
//  MenuRow.h
//  TestOC2
//
//  通用菜单行模型（设置 / 我的 页面共用）
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, MenuRowStyle) {
    MenuRowStyleDefault,      // 纯展示
    MenuRowStyleDisclosure,   // 右侧箭头，可点击
    MenuRowStyleSwitch,       // 右侧开关
    MenuRowStyleDestructive,  // 红色警示操作
};

@interface MenuRow : NSObject

@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy, nullable) NSString *subtitle;
@property (nonatomic, copy, nullable) NSString *iconName;   // SF Symbol 名称
@property (nonatomic, copy, nullable) NSString *value;      // 右侧灰色文字
@property (nonatomic, assign) MenuRowStyle style;
@property (nonatomic, assign) BOOL on;                      // 开关状态

/// 点击回调（sender 为当前控制器，便于弹框）
@property (nonatomic, copy, nullable) void (^tapHandler)(UIViewController *sender);
/// 开关回调
@property (nonatomic, copy, nullable) void (^switchHandler)(BOOL on);

+ (instancetype)rowWithTitle:(NSString *)title
                    iconName:(nullable NSString *)iconName
                       style:(MenuRowStyle)style;

@end

NS_ASSUME_NONNULL_END