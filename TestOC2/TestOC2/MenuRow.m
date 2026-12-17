//
//  MenuRow.m
//  TestOC2
//

#import "MenuRow.h"

@implementation MenuRow

+ (instancetype)rowWithTitle:(NSString *)title
                    iconName:(NSString *)iconName
                       style:(MenuRowStyle)style {
    MenuRow *row = [[MenuRow alloc] init];
    row.title = title;
    row.iconName = iconName;
    row.style = style;
    return row;
}

@end