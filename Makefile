CC = clang
CFLAGS = -Wall -Wextra -O2 -fobjc-arc
LDFLAGS = -framework Cocoa -framework CoreFoundation -framework IOKit -framework ApplicationServices

all: visualizer_app grid_demo circle_demo

visualizer_app: main.o HapticView.o MacHaptics.o
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $^

grid_demo: grid_demo.o MacHaptics.o
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $^

circle_demo: circle_demo.o MacHaptics.o
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $^

main.o: main.m HapticView.h MacHaptics.h
	$(CC) $(CFLAGS) -c $< -o $@

HapticView.o: HapticView.m HapticView.h MacHaptics.h
	$(CC) $(CFLAGS) -c $< -o $@

grid_demo.o: grid_demo.c MacHaptics.h
	$(CC) $(CFLAGS) -c $< -o $@

circle_demo.o: circle_demo.c MacHaptics.h
	$(CC) $(CFLAGS) -c $< -o $@

MacHaptics.o: MacHaptics.c MacHaptics.h
	$(CC) $(CFLAGS) -c $< -o $@

clean:
	rm -f *.o visualizer_app grid_demo circle_demo

.PHONY: all clean
