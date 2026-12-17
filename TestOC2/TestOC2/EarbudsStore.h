//
//  EarbudsStore.h
//  TestOC2
//
//  蓝牙耳机演示数据（模拟设备状态，非真实蓝牙连接）
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// 降噪模式
typedef NS_ENUM(NSInteger, NoiseMode) {
    NoiseModeANC = 0,        // 降噪
    NoiseModeTransparency,   // 通透
    NoiseModeOff,            // 关闭
};

@interface EarbudsStore : NSObject

+ (instancetype)sharedStore;

@property (nonatomic, copy) NSString *deviceName;          // 设备名
@property (nonatomic, assign, getter=isConnected) BOOL connected;

@property (nonatomic, assign) NSInteger leftBattery;       // 左耳电量 0~100
@property (nonatomic, assign) NSInteger rightBattery;      // 右耳电量 0~100
@property (nonatomic, assign) NSInteger caseBattery;       // 充电盒电量 0~100

@property (nonatomic, assign) NoiseMode noiseMode;
@property (nonatomic, copy) NSString *eqPreset;            // 音效预设

@property (nonatomic, assign) BOOL spatialAudio;           // 空间音频
@property (nonatomic, assign) BOOL inEarDetection;         // 入耳检测
@property (nonatomic, assign) BOOL gameMode;               // 游戏模式（低延迟）
@property (nonatomic, assign) BOOL dualConnection;         // 双设备连接

@property (nonatomic, copy) NSString *firmwareVersion;     // 固件版本

@end

NS_ASSUME_NONNULL_END