//
//  RegisterViewController.m
//  TestOC2
//

#import "RegisterViewController.h"
#import "UserStore.h"

@interface RegisterViewController () <UITextFieldDelegate>

@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) UITextField *phoneField;
@property (nonatomic, strong) UITextField *passwordField;
@property (nonatomic, strong) UITextField *confirmField;
@property (nonatomic, strong) UIButton *agreeButton;   // 协议勾选
@property (nonatomic, strong) UILabel *errorLabel;

@end

@implementation RegisterViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"注册";
    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];
    [self buildUI];

    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardChanged:) name:UIKeyboardWillChangeFrameNotification object:nil];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark - UI

- (void)buildUI {
    UILabel *titleLabel = [[UILabel alloc] init];
    titleLabel.text = @"创建你的账号";
    titleLabel.font = [UIFont systemFontOfSize:24 weight:UIFontWeightBold];
    titleLabel.textColor = [UIColor labelColor];

    UILabel *subtitleLabel = [[UILabel alloc] init];
    subtitleLabel.text = @"注册后即可管理你的蓝牙耳机";
    subtitleLabel.font = [UIFont systemFontOfSize:14];
    subtitleLabel.textColor = [UIColor secondaryLabelColor];

    _phoneField = [self makeFieldWithIcon:@"iphone" placeholder:@"手机号"];
    _phoneField.keyboardType = UIKeyboardTypePhonePad;

    _passwordField = [self makeFieldWithIcon:@"lock" placeholder:@"设置密码（至少 6 位）"];
    _passwordField.secureTextEntry = YES;

    _confirmField = [self makeFieldWithIcon:@"lock.rotation" placeholder:@"确认密码"];
    _confirmField.secureTextEntry = YES;
    _confirmField.returnKeyType = UIReturnKeyDone;

    _errorLabel = [[UILabel alloc] init];
    _errorLabel.font = [UIFont systemFontOfSize:13];
    _errorLabel.textColor = [UIColor systemRedColor];
    _errorLabel.hidden = YES;

    // 协议勾选行
    _agreeButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [_agreeButton setImage:[UIImage systemImageNamed:@"circle"] forState:UIControlStateNormal];
    [_agreeButton setImage:[UIImage systemImageNamed:@"checkmark.circle.fill"] forState:UIControlStateSelected];
    _agreeButton.tintColor = [UIColor systemBlueColor];
    [_agreeButton addTarget:self action:@selector(toggleAgree) forControlEvents:UIControlEventTouchUpInside];
    [self updateAgreeIcon];

    UILabel *agreeLabel = [[UILabel alloc] init];
    agreeLabel.text = @"我已阅读并同意《用户协议》与《隐私政策》";
    agreeLabel.font = [UIFont systemFontOfSize:13];
    agreeLabel.textColor = [UIColor secondaryLabelColor];

    UIStackView *agreeRow = [[UIStackView alloc] initWithArrangedSubviews:@[_agreeButton, agreeLabel]];
    agreeRow.axis = UILayoutConstraintAxisHorizontal;
    agreeRow.alignment = UIStackViewAlignmentCenter;
    agreeRow.spacing = 6;

    UIButton *registerButton = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButtonConfiguration *config = [UIButtonConfiguration filledButtonConfiguration];
    config.baseBackgroundColor = [UIColor systemBlueColor];
    config.cornerStyle = UIButtonConfigurationCornerStyleLarge;
    config.title = @"注 册";
    registerButton.configuration = config;
    [registerButton addTarget:self action:@selector(registerTapped) forControlEvents:UIControlEventTouchUpInside];
    [registerButton.heightAnchor constraintEqualToConstant:50].active = YES;

    UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[
        titleLabel, subtitleLabel,
        [self spacerView:24],
        _phoneField, _passwordField, _confirmField, _errorLabel,
        agreeRow,
        [self spacerView:12],
        registerButton,
    ]];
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
        [stack.topAnchor constraintEqualToAnchor:_scrollView.contentLayoutGuide.topAnchor constant:24],
        [stack.bottomAnchor constraintLessThanOrEqualToAnchor:_scrollView.contentLayoutGuide.bottomAnchor constant:-40],
    ]];
}

- (UIView *)spacerView:(CGFloat)height {
    UIView *view = [[UIView alloc] init];
    [view.heightAnchor constraintEqualToConstant:height].active = YES;
    return view;
}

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
}

#pragma mark - UITextFieldDelegate

- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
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
    } else if (textField == self.passwordField) {
        [self.confirmField becomeFirstResponder];
    } else {
        [textField resignFirstResponder];
        [self registerTapped];
    }
    return YES;
}

- (BOOL)textFieldShouldBeginEditing:(UITextField *)textField {
    self.errorLabel.hidden = YES;
    return YES;
}

#pragma mark - Actions

- (void)toggleAgree {
    self.agreeButton.selected = !self.agreeButton.isSelected;
    [self updateAgreeIcon];
}

- (void)updateAgreeIcon {
    UIImage *icon = [UIImage systemImageNamed:self.agreeButton.isSelected ? @"checkmark.circle.fill" : @"circle"];
    [self.agreeButton setImage:icon forState:UIControlStateNormal];
}

- (void)registerTapped {
    [self.view endEditing:YES];

    NSString *phone = self.phoneField.text;
    NSString *password = self.passwordField.text;
    NSString *confirm = self.confirmField.text;

    NSString *error = nil;
    if (!self.agreeButton.isSelected) {
        error = @"请先阅读并同意用户协议与隐私政策";
    } else if (![password isEqualToString:confirm]) {
        error = @"两次输入的密码不一致";
    } else {
        // 注册成功会写入登录态并发送通知，SceneDelegate 负责切换根控制器
        if (![[UserStore sharedStore] registerPhone:phone password:password error:&error]) {
            // error 由 UserStore 填充
        }
    }

    if (error) {
        self.errorLabel.text = error;
        self.errorLabel.hidden = NO;
        [self shakeView:self.phoneField];
    }
}

- (void)shakeView:(UIView *)view {
    CAKeyframeAnimation *shake = [CAKeyframeAnimation animationWithKeyPath:@"transform.translation.x"];
    shake.values = @[@0, @-8, @8, @-6, @6, @0];
    shake.keyTimes = @[@0, @0.2, @0.4, @0.6, @0.8, @1];
    shake.duration = 0.3;
    [view.layer addAnimation:shake forKey:@"shake"];
}

@end