//
//  MenuTableViewController.h
//  TestOC2
//
//  通用分组菜单列表控制器：子类只需填充 sectionTitles / sections
//

#import <UIKit/UIKit.h>

@class MenuRow;

NS_ASSUME_NONNULL_BEGIN

@interface MenuTableViewController : UITableViewController

@property (nonatomic, copy) NSArray<NSString *> *sectionTitles;
@property (nonatomic, copy) NSArray<NSArray<MenuRow *> *> *sections;

@end

NS_ASSUME_NONNULL_END