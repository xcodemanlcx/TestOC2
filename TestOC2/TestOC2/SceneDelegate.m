//
//  SceneDelegate.m
//  TestOC2
//
//  Created by leichunxiang on 2026/12/14.
//

#import "SceneDelegate.h"
#import "ViewController.h"
#import "LoginViewController.h"
#import "UserStore.h"

@implementation SceneDelegate

- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)connectionOptions {
    // 根据登录态决定根控制器：已登录进主 TabBar，未登录进登录页
    self.window.rootViewController = [self makeRootViewController];
    [self.window makeKeyAndVisible];

    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(userDidChange:)
                                                 name:LCXUserDidChangeNotification
                                               object:nil];
}

- (void)sceneDidDisconnect:(UIScene *)scene {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)sceneDidBecomeActive:(UIScene *)scene {
}

- (void)sceneWillResignActive:(UIScene *)scene {
}

- (void)sceneWillEnterForeground:(UIScene *)scene {
}

- (void)sceneDidEnterBackground:(UIScene *)scene {
}

#pragma mark - 根控制器切换

- (UIViewController *)makeRootViewController {
    UserStore *users = [UserStore sharedStore];
    if (users.isLoggedIn || users.guestMode) {
        return [[ViewController alloc] init];
    }
    return [[UINavigationController alloc] initWithRootViewController:[LoginViewController new]];
}

- (void)userDidChange:(NSNotification *)note {
    if (!self.window) { return; }
    UIViewController *root = [self makeRootViewController];
    [UIView transitionWithView:self.window
                      duration:0.35
                       options:UIViewAnimationOptionTransitionCrossDissolve
                    animations:^{
        self.window.rootViewController = root;
    } completion:nil];
}

@end