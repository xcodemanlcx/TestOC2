//
//  ProfileViewController.m
//  TestOC2
//

#import "ProfileViewController.h"
#import "MenuRow.h"
#import "EarbudsStore.h"
#import "UserStore.h"
#import "LoginViewController.h"

@interface ProfileViewController ()

@property (nonatomic, weak) UILabel *nameLabel;   // 头部昵称

@end

@implementation ProfileViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"我的";
//    self.navigationController.navigationBar.prefersLargeTitles = YES;
    [self setupHeader];
    [self setupFooter];
    [self buildRows];

    // 系统字号变化时重新计算头部高度
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(contentSizeCategoryChanged)
                                                 name:UIContentSizeCategoryDidChangeNotification
                                               object:nil];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self resizeHeaderIfNeeded];
}

- (void)contentSizeCategoryChanged {
    [self resizeHeaderIfNeeded];
    [self.tableView reloadData];
}

/// 头部宽度跟随表格，高度按内容自适应（动态字体 / 横竖屏 / iPad 分屏）
- (void)resizeHeaderIfNeeded {
    UIView *header = self.tableView.tableHeaderView;
    if (!header) { return; }
    CGFloat width = CGRectGetWidth(self.tableView.bounds);
    if (width <= 0) { return; }
    CGFloat oldWidth = CGRectGetWidth(header.frame);
    CGFloat oldHeight = CGRectGetHeight(header.frame);
    header.frame = CGRectMake(0, 0, width, oldHeight);
    CGSize fitting = [header systemLayoutSizeFittingSize:UILayoutFittingCompressedSize];
    CGFloat height = MAX(88, fitting.height);
    if (oldWidth != width || oldHeight != height) {
        header.frame = CGRectMake(0, 0, width, height);
        self.tableView.tableHeaderView = header;
    }
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self buildRows];
    [self.tableView reloadData];

    // 昵称：已登录显示脱敏手机号，游客显示“未登录”
    UserStore *users = [UserStore sharedStore];
    if (users.isLoggedIn) {
        self.nameLabel.text = [UserStore maskedPhone:users.currentUserPhone];
    } else {
        self.nameLabel.text = @"未登录";
    }
}

#pragma mark - 头部 / 底部

- (void)setupHeader {
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 0, 88)];

    UIImageView *avatar = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"person.crop.circle.fill"
                                                                         withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:64 weight:UIImageSymbolWeightRegular]]];
    avatar.tintColor = [UIColor systemBlueColor];
    avatar.translatesAutoresizingMaskIntoConstraints = NO;

    UILabel *nameLabel = [[UILabel alloc] init];
    nameLabel.text = @"OC 用户";
    nameLabel.font = [[UIFontMetrics defaultMetrics] scaledFontForFont:[UIFont systemFontOfSize:22 weight:UIFontWeightBold]];
    nameLabel.adjustsFontForContentSizeCategory = YES;
    self.nameLabel = nameLabel;

    UILabel *subtitleLabel = [[UILabel alloc] init];
    subtitleLabel.text = @"享受每一刻好声音";
    subtitleLabel.font = [[UIFontMetrics defaultMetrics] scaledFontForFont:[UIFont systemFontOfSize:14]];
    subtitleLabel.adjustsFontForContentSizeCategory = YES;
    subtitleLabel.textColor = [UIColor secondaryLabelColor];

    UIStackView *textStack = [[UIStackView alloc] initWithArrangedSubviews:@[nameLabel, subtitleLabel]];
    textStack.axis = UILayoutConstraintAxisVertical;
    textStack.spacing = 4;

    UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[avatar, textStack]];
    stack.axis = UILayoutConstraintAxisHorizontal;
    stack.alignment = UIStackViewAlignmentCenter;
    stack.spacing = 16;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [header addSubview:stack];

    [NSLayoutConstraint activateConstraints:@[
        [stack.leadingAnchor constraintEqualToAnchor:header.leadingAnchor constant:28],
        [stack.topAnchor constraintEqualToAnchor:header.topAnchor constant:12],
        [stack.bottomAnchor constraintEqualToAnchor:header.bottomAnchor constant:-12],
    ]];
    self.tableView.tableHeaderView = header;
}

- (void)setupFooter {
    UILabel *footer = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 0, 60)];
    footer.text = @"蓝牙耳机 App Demo · v1.0.0 · 仅供学习演示";
    footer.font = [UIFont systemFontOfSize:12];
    footer.textColor = [UIColor tertiaryLabelColor];
    footer.textAlignment = NSTextAlignmentCenter;
    self.tableView.tableFooterView = footer;
}

#pragma mark - 数据

- (void)buildRows {
    EarbudsStore *store = [EarbudsStore sharedStore];
    UserStore *users = [UserStore sharedStore];
    __weak typeof(self) weakSelf = self;

    // ---- 账号 ----
    NSMutableArray<MenuRow *> *accountRows = [NSMutableArray array];
    if (users.isLoggedIn) {
        MenuRow *account = [MenuRow rowWithTitle:@"账号与安全" iconName:@"person.crop.circle" style:MenuRowStyleDisclosure];
        account.value = [UserStore maskedPhone:users.currentUserPhone];
        account.tapHandler = ^(UIViewController *sender) {
            NSString *masked = [UserStore maskedPhone:users.currentUserPhone];
            [weakSelf showAlertOn:sender title:@"账号与安全"
                          message:[NSString stringWithFormat:@"手机号：%@\n密码：点击修改\n（演示功能）", masked]];
        };
        [accountRows addObject:account];
    } else {
        MenuRow *login = [MenuRow rowWithTitle:@"登录 / 注册" iconName:@"person.crop.circle.badge.plus" style:MenuRowStyleDisclosure];
        login.subtitle = users.guestMode ? @"游客模式，登录后可同步偏好设置" : @"登录以解锁全部功能";
        login.tapHandler = ^(UIViewController *sender) {
            LoginViewController *loginVC = [LoginViewController new];
            UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:loginVC];
            nav.modalPresentationStyle = UIModalPresentationFullScreen;
            [sender presentViewController:nav animated:YES completion:nil];
        };
        [accountRows addObject:login];
    }
    // 游客模式下不提供“退出登录”
    if (users.isLoggedIn) {
        MenuRow *logout = [MenuRow rowWithTitle:@"退出登录" iconName:@"rectangle.portrait.and.arrow.right" style:MenuRowStyleDestructive];
        logout.tapHandler = ^(UIViewController *sender) {
            UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"退出登录"
                                                                           message:@"确定要退出当前账号吗？"
                                                                    preferredStyle:UIAlertControllerStyleAlert];
            [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
            [alert addAction:[UIAlertAction actionWithTitle:@"退出" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *action) {
                // 退出后 UserStore 发送通知，SceneDelegate 会切回登录页
                [[UserStore sharedStore] logout];
            }]];
            [sender presentViewController:alert animated:YES completion:nil];
        };
        [accountRows addObject:logout];
    }

    MenuRow *devices = [MenuRow rowWithTitle:@"我的设备" iconName:@"airpodspro" style:MenuRowStyleDisclosure];
    devices.value = @"1 台";
    devices.tapHandler = ^(UIViewController *sender) {
        NSString *status = store.isConnected ? @"已连接" : @"未连接";
        [weakSelf showAlertOn:sender title:@"我的设备" message:[NSString stringWithFormat:@"%@ · %@\n左耳 %ld%% / 右耳 %ld%% / 充电盒 %ld%%",
                                                                store.deviceName, status,
                                                                (long)store.leftBattery, (long)store.rightBattery, (long)store.caseBattery]];
    };

    MenuRow *stats = [MenuRow rowWithTitle:@"使用统计" iconName:@"chart.bar" style:MenuRowStyleDisclosure];
    stats.value = @"128 小时";
    stats.tapHandler = ^(UIViewController *sender) {
        [weakSelf showAlertOn:sender title:@"使用统计" message:@"累计聆听：128 小时\n本周聆听：6.5 小时\n降噪使用时长：42 小时\n（演示数据）"];
    };

    MenuRow *feedback = [MenuRow rowWithTitle:@"帮助与反馈" iconName:@"questionmark.circle" style:MenuRowStyleDisclosure];
    feedback.tapHandler = ^(UIViewController *sender) {
        [weakSelf showAlertOn:sender title:@"帮助与反馈" message:@"常见问题：连接失败怎么办？\n请尝试重置耳机后重新配对。\n反馈邮箱：feedback@ocpods.demo（演示）"];
    };

    MenuRow *rate = [MenuRow rowWithTitle:@"给我们评分" iconName:@"star" style:MenuRowStyleDisclosure];
    rate.tapHandler = ^(UIViewController *sender) {
        [weakSelf showAlertOn:sender title:@"感谢支持" message:@"你的五星好评是我们最大的动力！（演示）"];
    };

    MenuRow *about = [MenuRow rowWithTitle:@"关于我们" iconName:@"info.circle" style:MenuRowStyleDisclosure];
    about.value = @"v1.0.0";
    about.tapHandler = ^(UIViewController *sender) {
        [weakSelf showAlertOn:sender title:@"关于我们" message:@"OC Pods Demo v1.0.0\n一个用 Objective-C 编写的蓝牙耳机 App 演示。"];
    };

    self.sectionTitles = @[@"账号", @"我的设备", @"服务", @"关于"];
    self.sections = @[
        accountRows,
        @[devices, stats],
        @[feedback, rate],
        @[about],
    ];
}

- (void)showAlertOn:(UIViewController *)sender title:(NSString *)title message:(NSString *)message {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title
                                                                   message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"好的" style:UIAlertActionStyleDefault handler:nil]];
    [sender presentViewController:alert animated:YES completion:nil];
}

@end
