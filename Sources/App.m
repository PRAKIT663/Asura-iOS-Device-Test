#import <UIKit/UIKit.h>
#import <MetalKit/MetalKit.h>

extern int probe_ppu(void);

@interface ProbeView : UIViewController <MTKViewDelegate>
@end

@implementation ProbeView {
    UILabel *_status;
    id<MTLCommandQueue> _queue;
    BOOL _submitted;
    int _passed;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.systemBackgroundColor;
    _passed = probe_ppu();
    _status = [UILabel new];
    _status.numberOfLines = 0;
    _status.textAlignment = NSTextAlignmentCenter;
    _status.font = [UIFont preferredFontForTextStyle:UIFontTextStyleTitle3];
    _status.adjustsFontForContentSizeCategory = YES;
    id<MTLDevice> device = MTLCreateSystemDefaultDevice();
    _queue = [device newCommandQueue];
    [self report:_queue ? @"waiting for frame" : @"unavailable"];
    MTKView *surface = [[MTKView alloc] initWithFrame:CGRectZero device:device];
    surface.clearColor = MTLClearColorMake(0.08, 0.42, 0.56, 1.0);
    surface.delegate = self;
    surface.preferredFramesPerSecond = 10;
    UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[_status, surface]];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 16;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:stack];
    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [stack.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:24],
        [stack.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-24],
        [stack.centerYAnchor constraintEqualToAnchor:safe.centerYAnchor],
        [surface.heightAnchor constraintEqualToConstant:96]
    ]];
}
- (void)report:(NSString *)metal {
    _status.text = [NSString stringWithFormat:@"Asura iOS · Device test\nPPU arithmetic: %d/3\nMetal frame: %@", _passed, metal];
}
- (void)mtkView:(MTKView *)view drawableSizeWillChange:(CGSize)size {}
- (void)drawInMTKView:(MTKView *)view {
    if (_submitted || !_queue) return;
    MTLRenderPassDescriptor *pass = view.currentRenderPassDescriptor;
    id<CAMetalDrawable> drawable = view.currentDrawable;
    if (!pass || !drawable) return;
    id<MTLCommandBuffer> work = [_queue commandBuffer];
    id<MTLRenderCommandEncoder> encoder = [work renderCommandEncoderWithDescriptor:pass];
    if (!encoder) { view.paused = YES; [self report:@"encoder unavailable"]; return; }
    [encoder endEncoding];
    [work presentDrawable:drawable];
    [work addCompletedHandler:^(id<MTLCommandBuffer> result) {
        NSString *message = result.status == MTLCommandBufferStatusCompleted ? @"OK" :
            (result.error.localizedDescription ?: @"GPU error");
        dispatch_async(dispatch_get_main_queue(), ^{ view.paused = YES; [self report:message]; });
    }];
    _submitted = YES;
    [work commit];
}
@end

@interface AppDelegate : UIResponder <UIApplicationDelegate>
@property(strong, nonatomic) UIWindow *window;
@end

@implementation AppDelegate
- (BOOL)application:(UIApplication *)app didFinishLaunchingWithOptions:(NSDictionary *)options {
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    self.window.rootViewController = [ProbeView new];
    [self.window makeKeyAndVisible];
    return YES;
}
@end

int main(int argc, char **argv) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass(AppDelegate.class));
    }
}
