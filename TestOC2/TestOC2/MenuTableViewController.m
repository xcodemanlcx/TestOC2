//
//  MenuTableViewController.m
//  TestOC2
//

#import "MenuTableViewController.h"
#import "MenuRow.h"

static NSString * const kMenuCellID = @"MenuCell";

@implementation MenuTableViewController

- (instancetype)init {
    return [super initWithStyle:UITableViewStyleInsetGrouped];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];
    // 自适应行高（配合动态字体），iPad 上跟随可读宽度避免列表过宽
    self.tableView.estimatedRowHeight = 56;
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.cellLayoutMarginsFollowReadableWidth = YES;
    self.tableView.sectionHeaderTopPadding = 0;   // 收紧分组顶部留白
    self.tableView.separatorInset = UIEdgeInsetsMake(0, 52, 0, 0);
    [self.tableView registerClass:[UITableViewCell class] forCellReuseIdentifier:kMenuCellID];
}

#pragma mark - UITableViewDataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.sections.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.sections[section].count;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return self.sectionTitles[section];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:kMenuCellID forIndexPath:indexPath];
    MenuRow *row = self.sections[indexPath.section][indexPath.row];

    UIListContentConfiguration *content = row.subtitle.length > 0
        ? [UIListContentConfiguration subtitleCellConfiguration]
        : [UIListContentConfiguration cellConfiguration];
    content.text = row.title;
    content.secondaryText = row.subtitle;
    // 动态字体：跟随系统字号设置缩放
    content.textProperties.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
    content.textProperties.adjustsFontForContentSizeCategory = YES;
    content.secondaryTextProperties.font = [UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline];
    content.secondaryTextProperties.color = [UIColor secondaryLabelColor];
    content.secondaryTextProperties.adjustsFontForContentSizeCategory = YES;
    if (row.iconName.length > 0) {
        content.image = [UIImage systemImageNamed:row.iconName];
        content.imageProperties.tintColor = [UIColor systemBlueColor];
    }
    if (row.style == MenuRowStyleDestructive) {
        content.textProperties.color = [UIColor systemRedColor];
    }
    cell.contentConfiguration = content;

    // 右侧附件：开关 / 数值文字 / 箭头
    cell.accessoryView = nil;
    cell.accessoryType = UITableViewCellAccessoryNone;
    cell.selectionStyle = (row.style == MenuRowStyleSwitch) ? UITableViewCellSelectionStyleNone : UITableViewCellSelectionStyleDefault;

    if (row.style == MenuRowStyleSwitch) {
        UISwitch *sw = [[UISwitch alloc] init];
        sw.on = row.on;
        sw.tag = indexPath.section * 1000 + indexPath.row;
        [sw addTarget:self action:@selector(switchToggled:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = sw;
    } else if (row.value.length > 0 || row.style == MenuRowStyleDisclosure) {
        UIStackView *accessory = [[UIStackView alloc] init];
        accessory.axis = UILayoutConstraintAxisHorizontal;
        accessory.alignment = UIStackViewAlignmentCenter;
        accessory.spacing = 6;
        if (row.value.length > 0) {
            UILabel *valueLabel = [[UILabel alloc] init];
            valueLabel.text = row.value;
            valueLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline];
            valueLabel.adjustsFontForContentSizeCategory = YES;
            valueLabel.textColor = [UIColor secondaryLabelColor];
            [accessory addArrangedSubview:valueLabel];
        }
        if (row.style == MenuRowStyleDisclosure) {
            UIImage *chevron = [UIImage systemImageNamed:@"chevron.right"
                                   withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:13 weight:UIImageSymbolWeightSemibold]];
            UIImageView *chevronView = [[UIImageView alloc] initWithImage:chevron];
            chevronView.tintColor = [UIColor tertiaryLabelColor];
            [accessory addArrangedSubview:chevronView];
        }
        [accessory sizeToFit];
        cell.accessoryView = accessory;
    }
    return cell;
}

#pragma mark - UITableViewDelegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    MenuRow *row = self.sections[indexPath.section][indexPath.row];
    if (row.tapHandler) {
        row.tapHandler(self);
    }
}

#pragma mark - Actions

- (void)switchToggled:(UISwitch *)sender {
    NSInteger section = sender.tag / 1000;
    NSInteger row = sender.tag % 1000;
    MenuRow *menuRow = self.sections[section][row];
    menuRow.on = sender.on;
    if (menuRow.switchHandler) {
        menuRow.switchHandler(sender.on);
    }
}

@end
