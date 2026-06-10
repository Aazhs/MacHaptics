#include <stdio.h>
#include <math.h>
#include <unistd.h>
#include "MacHaptics.h"

int main(void) {
    if (init_trackpad_haptics() != 0) {
        fprintf(stderr, "Failed to initialize haptics.\n");
        return 1;
    }

    printf("Simulating an outward circular haptic pattern...\n");

    int steps = 50;
    double max_radius = 0.5;
    double angle_step = 0.4; // radians

    for (int i = 0; i < steps; i++) {
        // Expand the radius gradually
        double radius = max_radius * ((double)i / steps);
        double angle = i * angle_step;

        // Calculate coordinates from the center (0.5, 0.5)
        double x = 0.5 + radius * cos(angle);
        double y = 0.5 + radius * sin(angle);

        // Increase intensity as it moves outward
        double intensity = 0.1 + 0.9 * ((double)i / steps);

        // Clamp just to be safe
        if (x < 0.0) x = 0.0; if (x > 1.0) x = 1.0;
        if (y < 0.0) y = 0.0; if (y > 1.0) y = 1.0;

        printf("Click %2d: [x: %.2f, y: %.2f] | Intensity: %.2f\n", i + 1, x, y, intensity);
        
        trigger_trackpad_haptic(x, y, intensity);
        
        // Wait 80ms between clicks
        usleep(80000); 
    }

    cleanup_trackpad_haptics();
    printf("\nPattern completed.\n");

    return 0;
}
