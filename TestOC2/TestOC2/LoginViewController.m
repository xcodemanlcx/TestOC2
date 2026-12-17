//
//  LoginViewController.m
//  TestOC2
//

#import "LoginViewController.h"
#import "RegisterViewController.h"
#import "UserStore.h"

@interface LoginViewController () <UITextFieldDelegate>

@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) UITextField *phoneField;
@property (nonatomic, strong) UITextField *passwordField;
@property (nonatomic, strong) UILabel *errorLabel;
@property (nonatomic, strong) UIButton *loginButton;

@end

@implementation LoginViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];
    [self buildUI];

    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardChanged:) name:UIKeyboardWillChangeFrameNotification object:nil];

    // 演示钩子：启动参数 -LCXDemoOpenRegister YES 可直接打开注册页
    if ([[NSUserDefaults standardUserDefaults] boolForKey:@"LCXDemoOpenRegister"]) {
        [self openRegister];
    }
    // 演示钩子：启动参数 -LCXDemoSkipLogin YES 可模拟点击“跳过登录”
    if ([[NSUserDefaults standardUserDefaults] boolForKey:@"LCXDemoSkipLogin"]) {
        [[UserStore sharedStore] skipLogin];
    }
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    // 登录页隐藏导航栏，内容更贴近顶部
    [self.navigationController setNavigationBarHidden:YES animated:animated];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark - UI

- (void)buildUI {
    UIImageView *logo = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"airpodspro"
                                                             withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:64 weight:UIImageSymbolWeightLight]]];
    logo.tintColor = [UIColor systemBlueColor];
    logo.contentMode = UIViewContentModeScaleAspectFit;

    UILabel *titleLabel = [self labelWithText:@"OC Pods" font:[UIFont systemFontOfSize:28 weight:UIFontWeightBold] color:[UIColor labelColor]];
    UILabel *subtitleLabel = [self labelWithText:@"蓝牙耳机配套应用" font:[UIFont systemFontOfSize:15] color:[UIColor secondaryLabelColor]];

    _phoneField = [self makeFieldWithIcon:@"iphone" placeholder:@"请输入手机号"];
    _phoneField.keyboardType = UIKeyboardTypePhonePad;

    _passwordField = [self makeFieldWithIcon:@"lock" placeholder:@"请输入密码"];
    _passwordField.secureTextEntry = YES;
    _passwordField.returnKeyType = UIReturnKeyDone;

    UIButton *eyeButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [eyeButton setImage:[UIImage systemImageNamed:@"eye"] forState:UIControlStateNormal];
    [eyeButton addTarget:self action:@selector(togglePasswordVisible) forControlEvents:UIControlEventTouchUpInside];
    eyeButton.tintColor = [UIColor secondaryLabelColor];
    _passwordField.rightView = eyeButton;
    _passwordField.rightViewMode = UITextFieldViewModeAlways;

    _errorLabel = [self labelWithText:@"" font:[UIFont systemFontOfSize:13] color:[UIColor systemRedColor]];
    _errorLabel.hidden = YES;

    _loginButton = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButtonConfiguration *config = [UIButtonConfiguration filledButtonConfiguration];
    config.baseBackgroundColor = [UIColor systemBlueColor];
    config.cornerStyle = UIButtonConfigurationCornerStyleLarge;
    config.title = @"登 录";
    _loginButton.configuration = config;
    [_loginButton addTarget:self action:@selector(loginTapped) forControlEvents:UIControlEventTouchUpInside];

    UIButton *registerButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [registerButton setTitle:@"还没有账号？立即注册" forState:UIControlStateNormal];
    registerButton.titleLabel.font = [UIFont systemFontOfSize:15];
    [registerButton addTarget:self action:@selector(openRegister) forControlEvents:UIControlEventTouchUpInside];

    UILabel *demoHint = [self labelWithText:@"演示账号：13800000000 / 123456"
                                       font:[UIFont systemFontOfSize:12]
                                      color:[UIColor tertiaryLabelColor]];
    demoHint.textAlignment = NSTextAlignmentCenter;

    NSMutableArray<UIView *> *rows = [@[
        logo, titleLabel, subtitleLabel,
        [self spacerView:20],
        _phoneField, _passwordField, _errorLabel,
        [self spacerView:12],
        _loginButton, registerButton,
        [self spacerView:20],
        demoHint,
    ] mutableCopy];

    // 游客入口：仅当登录页作为根控制器时提供；
    // 从「我的」页模态弹出的登录框不再显示，避免再次跳过
    if (!self.presentingViewController) {
        UIButton *skipButton = [UIButton buttonWithType:UIButtonTypeSystem];
        [skipButton setTitle:@"跳过登录，先随便逛逛" forState:UIControlStateNormal];
        skipButton.titleLabel.font = [UIFont systemFontOfSize:14];
        [skipButton setTitleColor:[UIColor secondaryLabelColor] forState:UIControlStateNormal];
        [skipButton addTarget:self action:@selector(skipTapped) forControlEvents:UIControlEventTouchUpInside];
        [rows addObject:skipButton];
    }

    UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:rows];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 14;
    stack.alignment = UIStackViewAlignmentFill;
    stack.translatesAutoresizingMaskIntoConstraints = NO;

    _scrollView = [[UIScrollView alloc] init];
    _scrollView.translatesAutoresizingMaskIntoConstraints = NO;
    _scrollView.alwaysBounceVertical = YES;
    _scrollView.keyboardDismissMode = UIScrollViewKeyboardDismissModeInteractive;
    [_scrollView addSubview:stack];
    [self.view addSubview:_scrollView];

    // 内容顶部对齐（不再垂直居中，避免大屏上下留白过大）
    [NSLayoutConstraint activateConstraints:@[
        [_scrollView.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [_scrollView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_scrollView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [_scrollView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],

        [stack.centerXAnchor constraintEqualToAnchor:_scrollView.centerXAnchor],
        [stack.widthAnchor constraintEqualToAnchor:_scrollView.frameLayoutGuide.widthAnchor constant:-48],
        [stack.topAnchor constraintEqualToAnchor:_scrollView.contentLayoutGuide.topAnchor constant:32],
        [stack.bottomAnchor constraintLessThanOrEqualToAnchor:_scrollView.contentLayoutGuide.bottomAnchor constant:-40],

        [_loginButton.heightAnchor constraintEqualToConstant:50],
    ]];

    // 从「我的」页模态弹出时，提供关闭按钮（根控制器模式下不需要）
    if (self.presentingViewController) {
        UIButton *closeButton = [UIButton buttonWithType:UIButtonTypeSystem];
        [closeButton setImage:[UIImage systemImageNamed:@"xmark.circle.fill"] forState:UIControlStateNormal];
        closeButton.tintColor = [UIColor tertiaryLabelColor];
        [closeButton addTarget:self action:@selector(closeTapped) forControlEvents:UIControlEventTouchUpInside];
        closeButton.translatesAutoresizingMaskIntoConstraints = NO;
        [self.view addSubview:closeButton];
        [NSLayoutConstraint activateConstraints:@[
            [closeButton.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:8],
            [closeButton.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:20],
        ]];
    }
}

- (UILabel *)labelWithText:(NSString *)text font:(UIFont *)font color:(UIColor *)color {
    UILabel *label = [[UILabel alloc] init];
    label.text = text;
    label.font = font;
    label.textColor = color;
    label.textAlignment = NSTextAlignmentCenter;
    return label;
}

- (UIView *)spacerView:(CGFloat)height {
    UIView *view = [[UIView alloc] init];
    [view.heightAnchor constraintEqualToConstant:height].active = YES;
    return view;
}

/// 圆角输入框（带左侧图标）
- (UITextField *)makeFieldWithIcon:(NSString *)iconName placeholder:(NSString *)placeholder {
    UITextField *field = [[UITextField alloc] init];
    field.placeholder = placeholder;
    field.delegate = self;
    field.font = [UIFont systemFontOfSize:16];
    field.backgroundColor = [UIColor secondarySystemBackgroundColor];
    field.layer.cornerRadius = 12;
    field.layer.borderWidth = 1.0 / UIScreen.mainScreen.scale;
    field.layer.borderColor = [UIColor separatorColor].CGColor;
    [field.heightAnchor constraintEqualToConstant:50].active = YES;

    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:iconName]];
    icon.tintColor = [UIColor secondaryLabelColor];
    UIView *container = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 44, 50)];
    icon.frame = CGRectMake(14, 15, 20, 20);
    icon.contentMode = UIViewContentModeScaleAspectFit;
    [container addSubview:icon];
    field.leftView = container;
    field.leftViewMode = UITextFieldViewModeAlways;
    return field;
}

#pragma mark - Keyboard

- (void)keyboardChanged:(NSNotification *)note {
    CGRect end = [note.userInfo[UIKeyboardFrameEndUserInfoKey] CGRectValue];
    NSTimeInterval duration = [note.userInfo[UIKeyboardAnimationDurationUserInfoKey] doubleValue];
    BOOL visible = end.origin.y < UIScreen.mainScreen.bounds.size.height;
    UIEdgeInsets inset = self.scrollView.contentInset;
    inset.bottom = visible ? (CGRectGetHeight(self.view.bounds) - end.origin.y + 16) : 0;
    [UIView animateWithDuration:duration animations:^{
        self.scrollView.contentInset = inset;
        self.scrollView.scrollIndicatorInsets = inset;
    }];
    if (visible && self.activeField) {
        CGPoint target = [self.activeField convertPoint:CGPointMake(0, self.activeField.bounds.size.height) toView:self.scrollView];
        [self.scrollView setContentOffset:CGPointMake(0, target.y - self.scrollView.bounds.size.height / 2 + 80) animated:YES];
    }
}

/// 当前聚焦输入框
- (UITextField *)activeField {
    return self.phoneField.isFirstResponder ? self.phoneField : (self.passwordField.isFirstResponder ? self.passwordField : nil);
}

#pragma mark - UITextFieldDelegate

- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    // 手机号限制 11 位纯数字
    if (textField == self.phoneField) {
        if ([string rangeOfCharacterFromSet:[[NSCharacterSet decimalDigitCharacterSet] invertedSet]].location != NSNotFound) {
            return NO;
        }
        NSString *result = [textField.text stringByReplacingCharactersInRange:range withString:string];
        return result.length <= 11;
    }
    return YES;
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    if (textField == self.phoneField) {
        [self.passwordField becomeFirstResponder];
    } else {
        [textField resignFirstResponder];
        [self loginTapped];
    }
    return YES;
}

- (BOOL)textFieldShouldBeginEditing:(UITextField *)textField {
    self.errorLabel.hidden = YES;
    return YES;
}

#pragma mark - Actions

- (void)togglePasswordVisible {
    self.passwordField.secureTextEntry = !self.passwordField.secureTextEntry;
    UIButton *eye = (UIButton *)self.passwordField.rightView;
    [eye setImage:[UIImage systemImageNamed:self.passwordField.secureTextEntry ? @"eye" : @"eye.slash"] forState:UIControlStateNormal];
}

- (void)loginTapped {
    [self.view endEditing:YES];
    NSString *error = nil;
    if ([[UserStore sharedStore] loginPhone:self.phoneField.text password:self.passwordField.text error:&error]) {
        // 登录成功：UserStore 发送通知，SceneDelegate 切换根控制器
        return;
    }
    self.errorLabel.text = error;
    self.errorLabel.hidden = NO;
    [self shakeView:self.phoneField];
    [self shakeView:self.passwordField];
}

- (void)openRegister {
    [self.navigationController pushViewController:[RegisterViewController new] animated:YES];
}

- (void)skipTapped {
    // 进入游客模式：UserStore 发送通知，SceneDelegate 切换到主界面
    [[UserStore sharedStore] skipLogin];
}

- (void)closeTapped {
    [self dismissViewControllerAnimated:YES completion:nil];
}

/// 输入错误时抖动提示
- (void)shakeView:(UIView *)view {
    CAKeyframeAnimation *shake = [CAKeyframeAnimation animationWithKeyPath:@"transform.translation.x"];
    shake.values = @[@0, @-8, @8, @-6, @6, @0];
    shake.keyTimes = @[@0, @0.2, @0.4, @0.6, @0.8, @1];
    shake.duration = 0.3;
    [view.layer addAnimation:shake forKey:@"shake"];
}

@end