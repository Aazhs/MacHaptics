#import <Cocoa/Cocoa.h>
#import "HapticView.h"
#import "MacHaptics.h"

@interface AppDelegate : NSObject <NSApplicationDelegate>
@end

@implementation AppDelegate
- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)sender {
    return YES;
}
@end

int main(int argc, const char * argv[]) {
    (void)argc;
    (void)argv;
    @autoreleasepool {
        if (init_trackpad_haptics() != 0) {
            NSLog(@"Warning: Could not initialize haptics hardware. Visualizer will still run.");
        }
        
        NSApplication *app = [NSApplication sharedApplication];
        [app setActivationPolicy:NSApplicationActivationPolicyRegular];
        
        AppDelegate *delegate = [[AppDelegate alloc] init];
        [app setDelegate:delegate];
        
        // Create the main window
        NSRect frame = NSMakeRect(0, 0, 800, 500);
        NSWindow *window = [[NSWindow alloc] initWithContentRect:frame
                                                       styleMask:(NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskResizable)
                                                         backing:NSBackingStoreBuffered
                                                           defer:NO];
        [window setTitle:@"Trackpad Haptic Zones"];
        [window center];
        
        // Set our custom view
        HapticView *hapticView = [[HapticView alloc] initWithFrame:frame];
        [window setContentView:hapticView];
        [window makeKeyAndOrderFront:nil];
        
        [app activateIgnoringOtherApps:YES];
        [app run];
        
        cleanup_trackpad_haptics();
    }
    return 0;
}
