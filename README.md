# MacHaptics

A lightweight, native C library for triggering raw, precise haptic feedback on Apple Force Touch trackpads. 

Unlike standard AppKit APIs (`NSHapticFeedbackManager`) which only allow you to trigger 3 basic alignment patterns, MacHaptics uses Apple's private `MultitouchSupport.framework` to give you direct access to the trackpad's Taptic Engine, allowing for custom intensity values.

## Hardware Compatibility

🚨 **Apple Silicon Support** 🚨
This library was explicitly built and tested on **M1 Macs**. 
While the underlying Multitouch ID resolution *should* theoretically work across newer architectures, **I need help from the community to verify if this works on M2, M3, M4, and upcoming M5 chips.** 

If you test this on a newer chip, please open an issue or PR to let us know if it works, or if the IOKit registry / private framework calls have changed!

## Features

- **C-Native**: Easy to drop into any C, C++, or Objective-C project.
- **Variable Intensity**: Control the intensity of the trackpad click (from `0.0` to `1.0`).
- **Cross-Platform Stubs**: Includes `#ifdef` fallbacks for Linux and Windows, so your cross-platform apps will still compile (they just won't vibrate on non-Macs).
- **Interactive Demos included**: See exactly how to use the library through the included examples.

## Included Demos

1. **`visualizer_app`**: A full native macOS UI app that visually represents your trackpad on screen. Drag your finger across the physical trackpad to see it tracked in real-time, with haptic intensities changing depending on which zone your finger is currently in.
2. **`grid_demo`**: Run this from the terminal and drag your mouse around. It creates a "virtual texture" on your screen, firing tiny, crisp haptic bumps every time your cursor crosses an invisible 50-pixel grid.
3. **`circle_demo`**: A non-interactive terminal demo that mathematically fires haptics in a spiraling outward pattern, increasing in intensity over time.

## Projects Using MacHaptics

- [**NoPad**](https://github.com/Aazhs/NoPad): A menu bar app that aggressively deters you from using your trackpad to encourage a keyboard-only workflow, acting as a "digital shock collar" for your trackpad.

## How to Build & Run

Clone the repository, then run `make`:

```bash
# Build all demos
make

# Run the visualizer UI
./visualizer_app

# Run the screen texture grid
./grid_demo

# Run the spiral pattern
./circle_demo
```

## How to use in your own project

Simply copy `MacHaptics.h` and `MacHaptics.c` into your project.

```c
#include "MacHaptics.h"

int main() {
    // 1. Initialize
    init_trackpad_haptics();
    
    // 2. Trigger a click (x, y, intensity 0.0 to 1.0)
    trigger_trackpad_haptic(0.0, 0.0, 0.8);
    
    // 3. Cleanup
    cleanup_trackpad_haptics();
    return 0;
}
```

*Note: Be sure to compile your project with `-framework CoreFoundation` and `-framework IOKit`.*

## Disclaimer
This project uses private Apple frameworks (`MultitouchSupport.framework`). Apps using this library cannot be submitted to the Mac App Store. Use for internal tooling, sideloaded apps, and experimentation.
