#include "MacHaptics.h"

#ifdef __APPLE__

#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/IOKitLib.h>
#include <dlfcn.h>

typedef void* MTActuatorRef;

static void* mtLibrary = NULL;
static MTActuatorRef mtActuator = NULL;

typedef MTActuatorRef (*MTActuatorCreateFromDeviceIDFunc)(uint64_t);
typedef IOReturn (*MTActuatorActuateFunc)(MTActuatorRef, SInt32, UInt32, Float32, Float32);
typedef IOReturn (*MTActuatorOpenFunc)(MTActuatorRef);
typedef IOReturn (*MTActuatorCloseFunc)(MTActuatorRef);

static MTActuatorCreateFromDeviceIDFunc MTActuatorCreateFromDeviceID = NULL;
static MTActuatorActuateFunc MTActuatorActuate = NULL;
static MTActuatorOpenFunc MTActuatorOpen = NULL;
static MTActuatorCloseFunc MTActuatorClose = NULL;

int init_trackpad_haptics(void) {
    if (mtLibrary) return 0;

    mtLibrary = dlopen("/System/Library/PrivateFrameworks/MultitouchSupport.framework/MultitouchSupport", RTLD_NOW);
    if (!mtLibrary) return -1;

    MTActuatorCreateFromDeviceID = (MTActuatorCreateFromDeviceIDFunc)dlsym(mtLibrary, "MTActuatorCreateFromDeviceID");
    MTActuatorActuate = (MTActuatorActuateFunc)dlsym(mtLibrary, "MTActuatorActuate");
    MTActuatorOpen = (MTActuatorOpenFunc)dlsym(mtLibrary, "MTActuatorOpen");
    MTActuatorClose = (MTActuatorCloseFunc)dlsym(mtLibrary, "MTActuatorClose");

    if (!MTActuatorCreateFromDeviceID || !MTActuatorActuate) {
        dlclose(mtLibrary);
        mtLibrary = NULL;
        return -1;
    }

    CFMutableDictionaryRef matchingDict = IOServiceMatching("AppleMultitouchDevice");
    if (!matchingDict) {
        dlclose(mtLibrary);
        mtLibrary = NULL;
        return -1;
    }

    io_iterator_t iterator;
#if defined(MAC_OS_VERSION_12_0) && MAC_OS_X_VERSION_MIN_REQUIRED >= MAC_OS_VERSION_12_0
    mach_port_t masterPort = kIOMainPortDefault;
#else
    mach_port_t masterPort = 0;
#endif

    if (IOServiceGetMatchingServices(masterPort, matchingDict, &iterator) != kIOReturnSuccess) {
        dlclose(mtLibrary);
        mtLibrary = NULL;
        return -1;
    }

    io_service_t service;
    while ((service = IOIteratorNext(iterator)) != 0) {
        CFTypeRef devID = IORegistryEntryCreateCFProperty(service, CFSTR("Multitouch ID"), kCFAllocatorDefault, 0);
        if (devID) {
            uint64_t id_val = 0;
            if (CFGetTypeID(devID) == CFNumberGetTypeID()) {
                CFNumberGetValue((CFNumberRef)devID, kCFNumberSInt64Type, &id_val);
            }
            CFRelease(devID);
            
            if (id_val != 0) {
                mtActuator = MTActuatorCreateFromDeviceID(id_val);
                if (mtActuator) {
                    if (MTActuatorOpen) {
                        MTActuatorOpen(mtActuator);
                    }
                    IOObjectRelease(service);
                    break;
                }
            }
        }
        IOObjectRelease(service);
    }
    IOObjectRelease(iterator);

    if (!mtActuator) {
        dlclose(mtLibrary);
        mtLibrary = NULL;
        return -1;
    }

    return 0;
}

int trigger_trackpad_haptic(double x, double y, double intensity) {
    if (!mtActuator || !MTActuatorActuate) return -1;

    SInt32 actuationID = 1; 

    if (intensity > 0.8) actuationID = 6;      
    else if (intensity > 0.5) actuationID = 5; 
    else if (intensity > 0.2) actuationID = 4; 
    else if (intensity > 0.0) actuationID = 3; 
    else actuationID = 1;                     

    IOReturn result = MTActuatorActuate(mtActuator, actuationID, 0, (Float32)x, (Float32)y);
    return (result == kIOReturnSuccess) ? 0 : -1;
}

void cleanup_trackpad_haptics(void) {
    if (mtActuator && MTActuatorClose) {
        MTActuatorClose(mtActuator);
    }
    if (mtLibrary) {
        dlclose(mtLibrary);
        mtLibrary = NULL;
    }
    mtActuator = NULL;
}

#else

int init_trackpad_haptics(void) { return -1; }
int trigger_trackpad_haptic(double x, double y, double intensity) { return -1; }
void cleanup_trackpad_haptics(void) {}

#endif
