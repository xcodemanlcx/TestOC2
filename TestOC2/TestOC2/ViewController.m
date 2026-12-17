//
//  ViewController.m
//  TestOC2
//
//  Created by leichunxiang on 2026/12/14.
//

#import "ViewController.h"
#import "FeaturesViewController.h"
#import "ProfileViewController.h"

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];

    FeaturesViewController *features = [[FeaturesViewController alloc] init];
    ProfileViewController *profile = [[ProfileViewController alloc] init];

    features.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"功能"
                                                        image:[UIImage systemImageNamed:@"headphones"]
                                                          tag:0];
    profile.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"我的"
                                                       image:[UIImage systemImageNamed:@"person.crop.circle"]
                                                         tag:1];

    // 设置入口已移至「功能」页右上角，Tab 只保留两个
    self.viewControllers = @[
        [[UINavigationController alloc] initWithRootViewController:features],
        [[UINavigationController alloc] initWithRootViewController:profile],
    ];

    // 演示钩子：启动参数 -LCXDemoSelectTab N 可直接选中指定 Tab
    NSInteger tabIndex = [[NSUserDefaults standardUserDefaults] integerForKey:@"LCXDemoSelectTab"];
    if (tabIndex > 0 && tabIndex < (NSInteger)self.viewControllers.count) {
        self.selectedIndex = tabIndex;
    }
}

@end