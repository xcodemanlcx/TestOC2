//
//  EarbudsStore.m
//  TestOC2
//

#import "EarbudsStore.h"

@implementation EarbudsStore

+ (instancetype)sharedStore {
    static EarbudsStore *store = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        store = [[EarbudsStore alloc] init];
    });
    return store;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _deviceName = @"OC Pods Pro";
        _connected = YES;
        _leftBattery = 85;
        _rightBattery = 90;
        _caseBattery = 60;
        _noiseMode = NoiseModeANC;
        _eqPreset = @"均衡";
        _spatialAudio = NO;
        _inEarDetection = YES;
        _gameMode = NO;
        _dualConnection = NO;
        _firmwareVersion = @"6A321";
    }
    return self;
}

@end