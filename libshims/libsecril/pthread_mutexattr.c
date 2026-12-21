/*
 * libsec-ril.so never calls pthread_mutexattr_init(). List::InitList() and six
 * other places call pthread_mutexattr_settype() on an uninitialised stack
 * pthread_mutexattr_t and pass it to pthread_mutex_init(). bionic settype only
 * replaces the type bits, so the pshared (0x10) and protocol (0x20) bits keep
 * whatever was on the stack. With both set, 32-bit pthread_mutex_init() returns
 * EINVAL and leaves a zeroed NORMAL mutex; the RIL then deadlocks on its first
 * nested List lock (StartIteration -> GetHeadPosition) and never opens
 * /dev/umts_ipc0. Give the blob a clean attribute: init first, then the type.
 */
#define LOG_TAG "libsecril_shim"

#include <dlfcn.h>
#include <errno.h>
#include <pthread.h>
#include <stdio.h>
#include <string.h>
#include <sys/system_properties.h>
#include <time.h>

#include <log/log.h>

int pthread_mutexattr_settype(pthread_mutexattr_t* attr, int type) {
    static int logged;

    if (type < PTHREAD_MUTEX_NORMAL || type > PTHREAD_MUTEX_ERRORCHECK) {
        return EINVAL;
    }
    if (!__sync_lock_test_and_set(&logged, 1)) {
        /*
         * The main log buffer is a 64 KiB ring on this low-RAM build and the line
         * is gone within about two minutes; the kernel ring is 64 KiB too. A
         * property stays until reboot, so also record the call there.
         */
        char value[PROP_VALUE_MAX];
        struct timespec ts;
        Dl_info info;
        const char* caller = "?";
        /* libsqlite in the same load group also binds here; name the first caller. */
        if (dladdr(__builtin_return_address(0), &info) && info.dli_fname) {
            const char* base = strrchr(info.dli_fname, '/');
            caller = base ? base + 1 : info.dli_fname;
        }
        clock_gettime(CLOCK_BOOTTIME, &ts);
        snprintf(value, sizeof(value), "attr=0x%lx type=%d boottime=%ld caller=%s",
                 (unsigned long)*attr, type, (long)ts.tv_sec, caller);
        __system_property_set("vendor.ril.secril_shim.settype", value);
        ALOGI("pthread_mutexattr_settype interposed (caller %s, caller attr was 0x%lx, type %d)",
              caller, (unsigned long)*attr, type);
    }
    /* PTHREAD_MUTEX_DEFAULT: process-private, no priority inheritance. */
    pthread_mutexattr_init(attr);
    /* Same as bionic: the type lives in the low four bits (MUTEXATTR_TYPE_MASK). */
    *attr = (*attr & ~0x000fL) | type;
    return 0;
}
