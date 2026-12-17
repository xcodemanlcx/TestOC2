//
//  SettingsViewController.m
//  TestOC2
//

#import "SettingsViewController.h"
#import "MenuRow.h"
#import "EarbudsStore.h"

@interface SettingsViewController ()

@property (nonatomic, copy) NSString *autoOffValue;      // 自动关机选项
@property (nonatomic, copy) NSString *promptLanguage;    // 提示音语言

@end

@implementation SettingsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"设置";
    self.navigationController.navigationBar.prefersLargeTitles = YES;
    [self buildRows];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self buildRows];
    [self.tableView reloadData];
}

- (void)buildRows {
    EarbudsStore *store = [EarbudsStore sharedStore];
    __weak typeof(self) weakSelf = self;

    // ---- 设备设置 ----
    MenuRow *buttonCustom = [MenuRow rowWithTitle:@"按键自定义" iconName:@"hand.tap" style:MenuRowStyleDisclosure];
    buttonCustom.subtitle = @"自定义双击 / 长按操作";
    buttonCustom.tapHandler = ^(UIViewController *sender) {
        [weakSelf showAlertOn:sender title:@"按键自定义" message:@"双击：播放/暂停\n长按：切换降噪模式\n（演示功能）"];
    };

    MenuRow *inEar = [MenuRow rowWithTitle:@"入耳检测" iconName:@"ear" style:MenuRowStyleSwitch];
    inEar.on = store.inEarDetection;
    inEar.switchHandler = ^(BOOL on) {
        [EarbudsStore sharedStore].inEarDetection = on;
    };

    MenuRow *autoOff = [MenuRow rowWithTitle:@"自动关机" iconName:@"power" style:MenuRowStyleDisclosure];
    autoOff.value = self.autoOffValue ?: @"10 分钟";
    autoOff.tapHandler = ^(UIViewController *sender) {
        [weakSelf showOptionsOn:sender title:@"自动关机" options:@[@"5 分钟", @"10 分钟", @"30 分钟", @"从不"] completion:^(NSString *choice) {
            weakSelf.autoOffValue = choice;
            [weakSelf.tableView reloadData];
        }];
    };

    MenuRow *promptLang = [MenuRow rowWithTitle:@"提示音语言" iconName:@"speaker.wave.2" style:MenuRowStyleDisclosure];
    promptLang.value = self.promptLanguage ?: @"简体中文";
    promptLang.tapHandler = ^(UIViewController *sender) {
        [weakSelf showOptionsOn:sender title:@"提示音语言" options:@[@"简体中文", @"English", @"日本語"] completion:^(NSString *choice) {
            weakSelf.promptLanguage = choice;
            [weakSelf.tableView reloadData];
        }];
    };

    // ---- 通用 ----
    MenuRow *firmware = [MenuRow rowWithTitle:@"固件更新" iconName:@"arrow.triangle.2.circlepath" style:MenuRowStyleDisclosure];
    firmware.subtitle = [NSString stringWithFormat:@"当前版本 %@", store.firmwareVersion];
    firmware.tapHandler = ^(UIViewController *sender) {
        [weakSelf showAlertOn:sender title:@"固件更新" message:@"当前已是最新版本（演示）"];
    };

    MenuRow *unbind = [MenuRow rowWithTitle:@"解除配对" iconName:@"xmark.circle" style:MenuRowStyleDestructive];
    unbind.tapHandler = ^(UIViewController *sender) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"解除配对"
                                                                       message:@"确定要解除与 OC Pods Pro 的配对吗？"
                                                                preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
        [alert addAction:[UIAlertAction actionWithTitle:@"解除配对" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *action) {
            [EarbudsStore sharedStore].connected = NO;
            [weakSelf showAlertOn:sender title:@"已解除配对" message:@"耳机已断开连接（演示）"];
        }]];
        [sender presentViewController:alert animated:YES completion:nil];
    };

    MenuRow *reset = [MenuRow rowWithTitle:@"恢复出厂设置" iconName:@"trash" style:MenuRowStyleDestructive];
    reset.tapHandler = ^(UIViewController *sender) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"恢复出厂设置"
                                                                       message:@"将清除耳机的所有个性化设置，确定继续吗？"
                                                                preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
        [alert addAction:[UIAlertAction actionWithTitle:@"重置" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *action) {
            EarbudsStore *s = [EarbudsStore sharedStore];
            s.noiseMode = NoiseModeANC;
            s.eqPreset = @"均衡";
            s.spatialAudio = NO;
            s.gameMode = NO;
            s.dualConnection = NO;
            s.inEarDetection = YES;
            [weakSelf showAlertOn:sender title:@"已重置" message:@"耳机已恢复出厂设置（演示）"];
        }]];
        [sender presentViewController:alert animated:YES completion:nil];
    };

    // ---- 支持 ----
    MenuRow *manual = [MenuRow rowWithTitle:@"使用手册" iconName:@"book" style:MenuRowStyleDisclosure];
    manual.tapHandler = ^(UIViewController *sender) {
        [weakSelf showAlertOn:sender title:@"使用手册" message:@"1. 打开充电盒靠近手机\n2. 长按配对键 3 秒\n3. 在蓝牙列表中选择 OC Pods Pro\n（演示内容）"];
    };

    MenuRow *support = [MenuRow rowWithTitle:@"联系客服" iconName:@"bubble.left.and.bubble.right" style:MenuRowStyleDisclosure];
    support.subtitle = @"support@ocpods.demo";
    support.tapHandler = ^(UIViewController *sender) {
        [weakSelf showAlertOn:sender title:@"联系客服" message:@"客服邮箱：support@ocpods.demo\n服务时间：9:00 - 21:00（演示）"];
    };

    self.sectionTitles = @[@"设备设置", @"通用", @"支持"];
    self.sections = @[
        @[buttonCustom, inEar, autoOff, promptLang],
        @[firmware, unbind, reset],
        @[manual, support],
    ];
}

#pragma mark - 弹框工具

- (void)showAlertOn:(UIViewController *)sender title:(NSString *)title message:(NSString *)message {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title
                                                                   message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"好的" style:UIAlertActionStyleDefault handler:nil]];
    [sender presentViewController:alert animated:YES completion:nil];
}

- (void)showOptionsOn:(UIViewController *)sender
                title:(NSString *)title
              options:(NSArray<NSString *> *)options
           completion:(void (^)(NSString *choice))completion {
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:title
                                                                   message:nil
                                                            preferredStyle:UIAlertControllerStyleActionSheet];
    for (NSString *option in options) {
        [sheet addAction:[UIAlertAction actionWithTitle:option style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            if (completion) { completion(option); }
        }]];
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    // iPad 适配：ActionSheet 必须以 popover 形式呈现，需要指定锚点
    sheet.popoverPresentationController.sourceView = sender.view;
    sheet.popoverPresentationController.sourceRect = CGRectMake(CGRectGetMidX(sender.view.bounds), CGRectGetMidY(sender.view.bounds), 0, 0);
    sheet.popoverPresentationController.permittedArrowDirections = 0;
    [sender presentViewController:sheet animated:YES completion:nil];
}

@end