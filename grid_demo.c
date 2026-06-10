#include <stdio.h>
#include <unistd.h>
#include <ApplicationServices/ApplicationServices.h>
#include "MacHaptics.h"

int main(void) {
    if (init_trackpad_haptics() != 0) {
        fprintf(stderr, "Failed to initialize haptics.\n");
        return 1;
    }

    printf("==========================================\n");
    printf("        VIRTUAL SCREEN TEXTURE DEMO       \n");
    printf("==========================================\n");
    printf("Move your mouse around the screen.\n");
    printf("You will feel a physical 'bump' on the trackpad\n");
    printf("every time the cursor crosses a 50-pixel grid line.\n\n");
    printf("This creates the illusion that your screen has a physical, bumpy texture!\n\n");
    printf("Running for 20 seconds...\n");

    CGPoint prev_pos = {-1, -1};
    int grid_size = 50;

    // Run for 2000 iterations at 10ms = 20 seconds
    for (int i = 0; i < 2000; i++) {
        CGEventRef event = CGEventCreate(NULL);
        if (!event) continue;
        CGPoint pos = CGEventGetLocation(event);
        CFRelease(event);

        if (prev_pos.x != -1) {
            int prev_gx = (int)prev_pos.x / grid_size;
            int prev_gy = (int)prev_pos.y / grid_size;
            int curr_gx = (int)pos.x / grid_size;
            int curr_gy = (int)pos.y / grid_size;

            // If we crossed a vertical or horizontal boundary
            if (curr_gx != prev_gx || curr_gy != prev_gy) {
                // Trigger a very crisp, subtle haptic click
                // We use intensity 0.1 to simulate a light physical texture
                trigger_trackpad_haptic(0, 0, 0.1); 
            }
        }

        prev_pos = pos;
        usleep(10000); // 10ms polling interval
    }

    cleanup_trackpad_haptics();
    printf("Demo finished.\n");

    return 0;
}
