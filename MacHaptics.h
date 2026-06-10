#ifndef MACHAPTICS_H
#define MACHAPTICS_H

#ifdef __cplusplus
extern "C" {
#endif

int init_trackpad_haptics(void);
int trigger_trackpad_haptic(double x, double y, double intensity);
void cleanup_trackpad_haptics(void);

#ifdef __cplusplus
}
#endif

#endif // MACHAPTICS_H
