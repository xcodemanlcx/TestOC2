//
//  FeaturesViewController.m
//  TestOC2
//

#import "FeaturesViewController.h"
#import "SettingsViewController.h"
#import "EarbudsStore.h"
#import <objc/runtime.h>

/// 动态字体：按系统字号设置缩放，保留字重
static UIFont *ScaledFont(CGFloat size, UIFontWeight weight) {
    return [[UIFontMetrics defaultMetrics] scaledFontForFont:[UIFont systemFontOfSize:size weight:weight]];
}

#pragma mark - 设备卡片 Cell

@interface DeviceCardCell : UITableViewCell

@property (nonatomic, copy, nullable) void (^onToggleConnection)(void);

- (void)configureWithStore:(EarbudsStore *)store;

@end

@implementation DeviceCardCell {
    UIImageView *_iconView;
    UILabel *_nameLabel;
    UILabel *_statusLabel;
    UILabel *_leftValue;
    UILabel *_rightValue;
    UILabel *_caseValue;
    UIProgressView *_leftBar;
    UIProgressView *_rightBar;
    UIProgressView *_caseBar;
    UIButton *_connectButton;
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        [self buildSubviews];
    }
    return self;
}

- (void)buildSubviews {
    _iconView = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"airpodspro"
                                                             withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:52 weight:UIImageSymbolWeightLight]]];
    _iconView.contentMode = UIViewContentModeScaleAspectFit;
    _iconView.tintColor = [UIColor systemBlueColor];
    [_iconView setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];

    _nameLabel = [[UILabel alloc] init];
    _nameLabel.font = ScaledFont(22, UIFontWeightBold);
    _nameLabel.adjustsFontForContentSizeCategory = YES;
    _nameLabel.numberOfLines = 0;   // 超大字号下允许换行，避免截断

    _statusLabel = [[UILabel alloc] init];
    _statusLabel.font = ScaledFont(14, UIFontWeightRegular);
    _statusLabel.adjustsFontForContentSizeCategory = YES;

    UIStackView *titleStack = [[UIStackView alloc] initWithArrangedSubviews:@[_nameLabel, _statusLabel]];
    titleStack.axis = UILayoutConstraintAxisVertical;
    titleStack.spacing = 4;

    UIStackView *topStack = [[UIStackView alloc] initWithArrangedSubviews:@[_iconView, titleStack]];
    topStack.axis = UILayoutConstraintAxisHorizontal;
    topStack.alignment = UIStackViewAlignmentCenter;
    topStack.spacing = 16;

    // 电量三列：左耳 / 右耳 / 充电盒
    UILabel *leftValue = nil, *rightValue = nil, *caseValue = nil;
    UIProgressView *leftBar = nil, *rightBar = nil, *caseBar = nil;
    UIStackView *batteryStack = [[UIStackView alloc] initWithArrangedSubviews:@[
        [self batteryColumnWithTitle:@"左耳" valueLabel:&leftValue bar:&leftBar],
        [self batteryColumnWithTitle:@"右耳" valueLabel:&rightValue bar:&rightBar],
        [self batteryColumnWithTitle:@"充电盒" valueLabel:&caseValue bar:&caseBar],
    ]];
    _leftValue = leftValue; _rightValue = rightValue; _caseValue = caseValue;
    _leftBar = leftBar; _rightBar = rightBar; _caseBar = caseBar;
    batteryStack.axis = UILayoutConstraintAxisHorizontal;
    batteryStack.distribution = UIStackViewDistributionFillEqually;
    batteryStack.spacing = 16;

    _connectButton = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButtonConfiguration *config = [UIButtonConfiguration filledButtonConfiguration];
    config.cornerStyle = UIButtonConfigurationCornerStyleLarge;
    config.baseBackgroundColor = [UIColor systemBlueColor];
    _connectButton.configuration = config;
    [_connectButton addTarget:self action:@selector(connectTapped) forControlEvents:UIControlEventTouchUpInside];

    UIStackView *rootStack = [[UIStackView alloc] initWithArrangedSubviews:@[topStack, batteryStack, _connectButton]];
    rootStack.axis = UILayoutConstraintAxisVertical;
    rootStack.spacing = 18;
    rootStack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentView addSubview:rootStack];

    UILayoutGuide *margins = self.contentView.layoutMarginsGuide;
    [NSLayoutConstraint activateConstraints:@[
        [rootStack.topAnchor constraintEqualToAnchor:margins.topAnchor constant:8],
        [rootStack.bottomAnchor constraintEqualToAnchor:margins.bottomAnchor constant:-8],
        [rootStack.leadingAnchor constraintEqualToAnchor:margins.leadingAnchor],
        [rootStack.trailingAnchor constraintEqualToAnchor:margins.trailingAnchor],
        [_connectButton.heightAnchor constraintEqualToConstant:44],
    ]];
}

- (UIStackView *)batteryColumnWithTitle:(NSString *)title
                             valueLabel:(UILabel **)outLabel
                                    bar:(UIProgressView **)outBar {
    UILabel *titleLabel = [[UILabel alloc] init];
    titleLabel.text = title;
    titleLabel.font = ScaledFont(12, UIFontWeightRegular);
    titleLabel.adjustsFontForContentSizeCategory = YES;
    titleLabel.textColor = [UIColor secondaryLabelColor];

    UILabel *valueLabel = [[UILabel alloc] init];
    valueLabel.font = ScaledFont(18, UIFontWeightSemibold);
    valueLabel.adjustsFontForContentSizeCategory = YES;
    valueLabel.adjustsFontSizeToFitWidth = YES;   // 超大字号下按宽度收缩，避免截断
    valueLabel.minimumScaleFactor = 0.5;
    *outLabel = valueLabel;

    UIProgressView *bar = [[UIProgressView alloc] initWithProgressViewStyle:UIProgressViewStyleDefault];
    bar.progressTintColor = [UIColor systemGreenColor];
    bar.trackTintColor = [UIColor tertiarySystemFillColor];
    *outBar = bar;

    UIStackView *column = [[UIStackView alloc] initWithArrangedSubviews:@[titleLabel, valueLabel, bar]];
    column.axis = UILayoutConstraintAxisVertical;
    column.spacing = 4;
    return column;
}

- (void)configureWithStore:(EarbudsStore *)store {
    BOOL connected = store.isConnected;

    _nameLabel.text = store.deviceName;
    _statusLabel.text = connected ? @"已连接" : @"未连接";
    _statusLabel.textColor = connected ? [UIColor systemGreenColor] : [UIColor secondaryLabelColor];
    _iconView.tintColor = connected ? [UIColor systemBlueColor] : [UIColor tertiaryLabelColor];

    _leftValue.text  = connected ? [NSString stringWithFormat:@"%ld%%", (long)store.leftBattery]  : @"--";
    _rightValue.text = connected ? [NSString stringWithFormat:@"%ld%%", (long)store.rightBattery] : @"--";
    _caseValue.text  = connected ? [NSString stringWithFormat:@"%ld%%", (long)store.caseBattery]  : @"--";
    _leftBar.progress  = connected ? store.leftBattery / 100.0  : 0;
    _rightBar.progress = connected ? store.rightBattery / 100.0 : 0;
    _caseBar.progress  = connected ? store.caseBattery / 100.0  : 0;

    UIButtonConfiguration *config = _connectButton.configuration;
    config.title = connected ? @"断开连接" : @"连接耳机";
    config.baseBackgroundColor = connected ? [UIColor systemGrayColor] : [UIColor systemBlueColor];
    _connectButton.configuration = config;
}

- (void)connectTapped {
    if (self.onToggleConnection) {
        self.onToggleConnection();
    }
}

@end

#pragma mark - 功能页

static NSString * const kDeviceCellID = @"DeviceCardCell";
static NSString * const kNoiseCellID = @"NoiseCell";
static NSString * const kFeatureCellID = @"FeatureCell";

@interface FeaturesViewController ()

@property (nonatomic, strong) EarbudsStore *store;
@property (nonatomic, assign) BOOL didOpenDemoSettings;

@end

@implementation FeaturesViewController

- (instancetype)init {
    return [super initWithStyle:UITableViewStyleInsetGrouped];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"功能";
    // 功能页保持小标题，避免从设置页返回时变成大标题
    self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    // 设置入口：右上角齿轮
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc]
        initWithImage:[UIImage systemImageNamed:@"gearshape"]
                style:UIBarButtonItemStylePlain
               target:self
               action:@selector(openSettings)];
    self.store = [EarbudsStore sharedStore];
    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];
    self.tableView.estimatedRowHeight = 80;
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.cellLayoutMarginsFollowReadableWidth = YES;
    self.tableView.sectionHeaderTopPadding = 0;   // 收紧分组顶部留白
    // insetGrouped 首个分组前自带约 35pt 顶部留白；放一个 10pt 的空 tableHeaderView 覆盖该留白
    self.tableView.tableHeaderView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 1, 10)];
    self.tableView.separatorInset = UIEdgeInsetsMake(0, 52, 0, 0);
    [self.tableView registerClass:[DeviceCardCell class] forCellReuseIdentifier:kDeviceCellID];
    [self.tableView registerClass:[UITableViewCell class] forCellReuseIdentifier:kNoiseCellID];
    [self.tableView registerClass:[UITableViewCell class] forCellReuseIdentifier:kFeatureCellID];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.tableView reloadData];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    // 演示钩子：启动参数 -LCXDemoOpenSettings YES 可直接进入设置页
    if (!self.didOpenDemoSettings && [[NSUserDefaults standardUserDefaults] boolForKey:@"LCXDemoOpenSettings"]) {
        self.didOpenDemoSettings = YES;
        [self openSettings];
    }
}

#pragma mark - UITableViewDataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 4;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    switch (section) {
        case 0: return 1;  // 设备卡片
        case 1: return 1;  // 降噪控制
        case 2: return 2;  // 音效
        case 3: return 4;  // 快捷功能
        default: return 0;
    }
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    switch (section) {
        case 1: return @"噪声控制";
        case 2: return @"声音";
        case 3: return @"快捷功能";
        default: return nil;
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0) {
        DeviceCardCell *cell = [tableView dequeueReusableCellWithIdentifier:kDeviceCellID forIndexPath:indexPath];
        [cell configureWithStore:self.store];
        __weak typeof(self) weakSelf = self;
        cell.onToggleConnection = ^{
            [weakSelf toggleConnection];
        };
        return cell;
    }

    if (indexPath.section == 1) {
        UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:kNoiseCellID forIndexPath:indexPath];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        UISegmentedControl *segment = [[UISegmentedControl alloc] initWithItems:@[@"降噪", @"通透", @"关闭"]];
        segment.selectedSegmentIndex = self.store.noiseMode;
        segment.enabled = self.store.isConnected;
        [segment addTarget:self action:@selector(noiseModeChanged:) forControlEvents:UIControlEventValueChanged];
        segment.translatesAutoresizingMaskIntoConstraints = NO;
        // 复用时先清理旧的附件视图
        for (UIView *sub in cell.contentView.subviews) { [sub removeFromSuperview]; }
        [cell.contentView addSubview:segment];
        UILayoutGuide *margins = cell.contentView.layoutMarginsGuide;
        [NSLayoutConstraint activateConstraints:@[
            [segment.topAnchor constraintEqualToAnchor:margins.topAnchor],
            [segment.bottomAnchor constraintEqualToAnchor:margins.bottomAnchor],
            [segment.leadingAnchor constraintEqualToAnchor:margins.leadingAnchor],
            [segment.trailingAnchor constraintEqualToAnchor:margins.trailingAnchor],
        ]];
        return cell;
    }

    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:kFeatureCellID forIndexPath:indexPath];
    cell.accessoryView = nil;
    cell.accessoryType = UITableViewCellAccessoryNone;
    cell.selectionStyle = UITableViewCellSelectionStyleDefault;

    UIListContentConfiguration *content = [UIListContentConfiguration subtitleCellConfiguration];
    content.imageProperties.tintColor = [UIColor systemBlueColor];
    content.textProperties.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
    content.secondaryTextProperties.color = [UIColor secondaryLabelColor];

    NSString *switchKey = nil;

    if (indexPath.section == 2) {
        if (indexPath.row == 0) {
            content.text = @"音效均衡器";
            content.secondaryText = self.store.eqPreset;
            content.image = [UIImage systemImageNamed:@"slider.horizontal.3"];
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        } else {
            content.text = @"空间音频";
            content.secondaryText = @"沉浸式环绕声效果";
            content.image = [UIImage systemImageNamed:@"waveform"];
            switchKey = @"spatialAudio";
        }
    } else {
        switch (indexPath.row) {
            case 0:
                content.text = @"入耳检测";
                content.secondaryText = @"摘下自动暂停，戴上继续播放";
                content.image = [UIImage systemImageNamed:@"ear"];
                switchKey = @"inEarDetection";
                break;
            case 1:
                content.text = @"游戏模式";
                content.secondaryText = @"低延迟，音画同步";
                content.image = [UIImage systemImageNamed:@"gamecontroller"];
                switchKey = @"gameMode";
                break;
            case 2:
                content.text = @"双设备连接";
                content.secondaryText = @"同时连接两台设备";
                content.image = [UIImage systemImageNamed:@"link"];
                switchKey = @"dualConnection";
                break;
            case 3:
                content.text = @"查找耳机";
                content.secondaryText = @"让耳机播放提示音";
                content.image = [UIImage systemImageNamed:@"magnifyingglass"];
                cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
                break;
        }
    }
    cell.contentConfiguration = content;

    if (switchKey) {
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        UISwitch *sw = [[UISwitch alloc] init];
        sw.on = [[self.store valueForKey:switchKey] boolValue];
        sw.enabled = self.store.isConnected;
        sw.accessibilityLabel = switchKey;   // 用 key 标识，避免 tag 冲突
        objc_setAssociatedObject(sw, @selector(switchTapped:), switchKey, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [sw addTarget:self action:@selector(switchTapped:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = sw;
    }
    return cell;
}

#pragma mark - UITableViewDelegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];

    if (indexPath.section == 2 && indexPath.row == 0) {
        [self showEQPicker];
    } else if (indexPath.section == 3 && indexPath.row == 3) {
        [self findEarbuds];
    }
}

#pragma mark - Actions

- (void)openSettings {
    [self.navigationController pushViewController:[SettingsViewController new] animated:YES];
}

- (void)toggleConnection {
    self.store.connected = !self.store.isConnected;
    [self.tableView reloadData];
}

- (void)noiseModeChanged:(UISegmentedControl *)sender {
    self.store.noiseMode = sender.selectedSegmentIndex;
}

- (void)switchTapped:(UISwitch *)sender {
    NSString *key = objc_getAssociatedObject(sender, @selector(switchTapped:));
    if (key) {
        [self.store setValue:@(sender.on) forKey:key];
    }
}

- (void)showEQPicker {
    if (!self.store.isConnected) {
        [self showAlertWithTitle:@"未连接" message:@"请先连接耳机后再调节音效"];
        return;
    }
    NSArray<NSString *> *presets = @[@"均衡", @"低音增强", @"人声", @"古典", @"流行"];
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"音效均衡器"
                                                                   message:nil
                                                            preferredStyle:UIAlertControllerStyleActionSheet];
    __weak typeof(self) weakSelf = self;
    for (NSString *preset in presets) {
        NSString *title = [preset isEqualToString:self.store.eqPreset] ? [preset stringByAppendingString:@" ✓"] : preset;
        [sheet addAction:[UIAlertAction actionWithTitle:title style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            weakSelf.store.eqPreset = preset;
            [weakSelf.tableView reloadData];
        }]];
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    // iPad 适配：ActionSheet 必须以 popover 形式呈现，需要指定锚点
    sheet.popoverPresentationController.sourceView = self.view;
    sheet.popoverPresentationController.sourceRect = CGRectMake(CGRectGetMidX(self.view.bounds), CGRectGetMidY(self.view.bounds), 0, 0);
    sheet.popoverPresentationController.permittedArrowDirections = 0;
    [self presentViewController:sheet animated:YES completion:nil];
}

- (void)findEarbuds {
    if (!self.store.isConnected) {
        [self showAlertWithTitle:@"未连接" message:@"请先连接耳机"];
        return;
    }
    [self showAlertWithTitle:@"查找耳机" message:@"正在让耳机播放提示音…（演示）"];
}

- (void)showAlertWithTitle:(NSString *)title message:(NSString *)message {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title
                                                                   message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"好的" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end