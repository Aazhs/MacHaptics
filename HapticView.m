#import "HapticView.h"
#import "MacHaptics.h"

@implementation HapticView {
    NSMutableArray<NSValue *> *activeTouches;
    NSColor *zoneColors[4];
    double zoneIntensities[4];
    
    int lastZoneIndex;
    NSPoint lastHapticPos;
    NSTimeInterval lastHapticTime;
    
    NSTrackingArea *trackingArea;
    id localEventMonitor;
}

- (instancetype)initWithFrame:(NSRect)frameRect {
    self = [super initWithFrame:frameRect];
    if (self) {
        self.wantsLayer = YES;
        self.allowedTouchTypes = NSTouchTypeMaskDirect | NSTouchTypeMaskIndirect;
        activeTouches = [NSMutableArray array];
        
        lastZoneIndex = -1;
        lastHapticPos = NSMakePoint(-1, -1);
        lastHapticTime = 0;
        
        // Define 4 zones from left to right with varying intensities
        zoneColors[0] = [NSColor colorWithCalibratedRed:0.2 green:0.8 blue:0.2 alpha:0.5]; // Low
        zoneColors[1] = [NSColor colorWithCalibratedRed:0.8 green:0.8 blue:0.2 alpha:0.5]; // Medium-Low
        zoneColors[2] = [NSColor colorWithCalibratedRed:0.8 green:0.5 blue:0.2 alpha:0.5]; // Medium-High
        zoneColors[3] = [NSColor colorWithCalibratedRed:0.8 green:0.2 blue:0.2 alpha:0.5]; // High
        
        zoneIntensities[0] = 0.1; // Low
        zoneIntensities[1] = 0.4; // Medium-Low
        zoneIntensities[2] = 0.7; // Medium-High
        zoneIntensities[3] = 1.0; // High
        
        // Trap cursor aggressively
        __weak typeof(self) weakSelf = self;
        localEventMonitor = [NSEvent addLocalMonitorForEventsMatchingMask:NSEventMaskMouseMoved | NSEventMaskLeftMouseDragged | NSEventMaskRightMouseDragged | NSEventMaskScrollWheel
                                                                  handler:^NSEvent *(NSEvent *event) {
            [weakSelf trapCursor];
            return event;
        }];
    }
    return self;
}

- (void)dealloc {
    if (localEventMonitor) {
        [NSEvent removeMonitor:localEventMonitor];
    }
}

- (void)trapCursor {
    NSWindow *window = self.window;
    if (!window || !window.isKeyWindow) return;
    
    NSPoint mouseLoc = [NSEvent mouseLocation];
    NSRect frame = window.frame;
    
    BOOL needsWarp = NO;
    CGFloat pad = 20.0;
    
    if (mouseLoc.x < NSMinX(frame) + pad) { mouseLoc.x = NSMinX(frame) + pad; needsWarp = YES; }
    if (mouseLoc.x > NSMaxX(frame) - pad) { mouseLoc.x = NSMaxX(frame) - pad; needsWarp = YES; }
    if (mouseLoc.y < NSMinY(frame) + pad) { mouseLoc.y = NSMinY(frame) + pad; needsWarp = YES; }
    if (mouseLoc.y > NSMaxY(frame) - pad) { mouseLoc.y = NSMaxY(frame) - pad; needsWarp = YES; }
    
    if (needsWarp) {
        CGFloat mainScreenHeight = NSMaxY([[[NSScreen screens] firstObject] frame]);
        CGPoint cgLoc = CGPointMake(mouseLoc.x, mainScreenHeight - mouseLoc.y);
        CGWarpMouseCursorPosition(cgLoc);
    }
}

- (void)viewDidMoveToWindow {
    [super viewDidMoveToWindow];
    if (self.window) {
        self.window.acceptsMouseMovedEvents = YES;
    }
}

- (BOOL)acceptsFirstResponder {
    return YES;
}

- (void)keyDown:(NSEvent *)event {
    if (event.keyCode == 53) { // ESC key
        [NSApp terminate:nil];
    } else if (event.keyCode == 12 && (event.modifierFlags & NSEventModifierFlagCommand)) { // Cmd+Q
        [NSApp terminate:nil];
    } else {
        [super keyDown:event];
    }
}

- (void)updateTrackingAreas {
    [super updateTrackingAreas];
    if (trackingArea) {
        [self removeTrackingArea:trackingArea];
    }
    trackingArea = [[NSTrackingArea alloc] initWithRect:self.bounds
                                                options:NSTrackingMouseEnteredAndExited | NSTrackingActiveInActiveApp
                                                  owner:self
                                               userInfo:nil];
    [self addTrackingArea:trackingArea];
}

- (void)mouseEntered:(NSEvent *)event {
    [NSCursor hide];
}

- (void)mouseExited:(NSEvent *)event {
    [NSCursor unhide];
}

- (void)drawRect:(NSRect)dirtyRect {
    [super drawRect:dirtyRect];
    
    NSRect bounds = self.bounds;
    CGFloat zoneWidth = bounds.size.width / 4.0;
    
    // Draw the 4 intensity zones
    for (int i = 0; i < 4; i++) {
        NSRect zoneRect = NSMakeRect(i * zoneWidth, 0, zoneWidth, bounds.size.height);
        [zoneColors[i] setFill];
        NSRectFill(zoneRect);
        
        // Draw label
        NSString *label = [NSString stringWithFormat:@"Intensity: %.1f", zoneIntensities[i]];
        NSDictionary *attributes = @{NSFontAttributeName: [NSFont boldSystemFontOfSize:14],
                                     NSForegroundColorAttributeName: [NSColor whiteColor]};
        NSSize size = [label sizeWithAttributes:attributes];
        NSPoint point = NSMakePoint(zoneRect.origin.x + (zoneWidth - size.width) / 2.0, bounds.size.height - 40.0);
        [label drawAtPoint:point withAttributes:attributes];
    }
    
    // Draw instructions
    NSMutableParagraphStyle *style = [[NSMutableParagraphStyle alloc] init];
    style.alignment = NSTextAlignmentCenter;
    NSDictionary *instrAttr = @{NSFontAttributeName: [NSFont boldSystemFontOfSize:16],
                                NSForegroundColorAttributeName: [[NSColor whiteColor] colorWithAlphaComponent:0.8],
                                NSParagraphStyleAttributeName: style};
    
    NSString *instructions = @"How it works:\n\n"
                             @"1. Touch your physical trackpad to begin.\n"
                             @"2. The dots represent absolute finger positions on the hardware, NOT your screen cursor.\n"
                             @"3. Drag across the colored zones to feel the different haptic intensities.\n"
                             @"4. Your mouse cursor is trapped to prevent breaking touches.\n"
                             @"Press ESC or Cmd+Q to quit.";
    
    NSRect textRect = NSMakeRect(40, bounds.size.height / 2.0 - 60, bounds.size.width - 80, 150);
    [instructions drawInRect:textRect withAttributes:instrAttr];
    
    // Draw current active touches
    [[NSColor whiteColor] setFill];
    for (NSValue *val in activeTouches) {
        NSPoint normPos = [val pointValue];
        // Convert normalized trackpad pos to view bounds
        CGFloat x = normPos.x * bounds.size.width;
        CGFloat y = normPos.y * bounds.size.height;
        
        NSRect dotRect = NSMakeRect(x - 20, y - 20, 40, 40);
        NSBezierPath *circle = [NSBezierPath bezierPathWithOvalInRect:dotRect];
        [circle fill];
    }
}

- (void)processTouches:(NSEvent *)event {
    [activeTouches removeAllObjects];
    
    NSSet<NSTouch *> *touches = [event touchesMatchingPhase:NSTouchPhaseTouching | NSTouchPhaseBegan | NSTouchPhaseMoved inView:self];
    
    NSTimeInterval now = [NSDate timeIntervalSinceReferenceDate];
    
    for (NSTouch *touch in touches) {
        NSPoint normPos = touch.normalizedPosition;
        [activeTouches addObject:[NSValue valueWithPoint:normPos]];
        
        // Determine which of the 4 zones this touch falls into based on X coordinate
        int zoneIndex = (int)(normPos.x * 4.0);
        if (zoneIndex < 0) zoneIndex = 0;
        if (zoneIndex > 3) zoneIndex = 3;
        
        double intensity = zoneIntensities[zoneIndex];
        
        // Distance moved since last haptic
        double dx = normPos.x - lastHapticPos.x;
        double dy = normPos.y - lastHapticPos.y;
        double dist = sqrt(dx*dx + dy*dy);
        
        // Trigger haptics IF:
        // 1. We just crossed into a new zone OR
        // 2. We moved a significant distance (creating a texture feeling) and enough time passed (rate limiting)
        BOOL changedZone = (zoneIndex != lastZoneIndex);
        BOOL movedEnough = (dist > 0.05); // 5% of trackpad distance
        BOOL timePassed = (now - lastHapticTime) > 0.05; // Max 20 Hz
        
        if (changedZone || (movedEnough && timePassed)) {
            trigger_trackpad_haptic(normPos.x, normPos.y, intensity);
            lastZoneIndex = zoneIndex;
            lastHapticPos = normPos;
            lastHapticTime = now;
        }
    }
    
    self.needsDisplay = YES;
    [self trapCursor]; // Trap on touches too, just in case
}

- (void)touchesBeganWithEvent:(NSEvent *)event {
    [self processTouches:event];
}

- (void)touchesMovedWithEvent:(NSEvent *)event {
    [self processTouches:event];
}

- (void)touchesEndedWithEvent:(NSEvent *)event {
    [activeTouches removeAllObjects];
    lastZoneIndex = -1; // Reset so next touch triggers immediately
    self.needsDisplay = YES;
    [self trapCursor];
}

- (void)touchesCancelledWithEvent:(NSEvent *)event {
    [activeTouches removeAllObjects];
    lastZoneIndex = -1;
    self.needsDisplay = YES;
    [self trapCursor];
}

@end
