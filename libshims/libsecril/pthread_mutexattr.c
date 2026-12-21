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

#include <errno.h>
#include <pthread.h>

#include <log/log.h>

int pthread_mutexattr_settype(pthread_mutexattr_t* attr, int type) {
    static int logged;

    if (type < PTHREAD_MUTEX_NORMAL || type > PTHREAD_MUTEX_ERRORCHECK) {
        return EINVAL;
    }
    if (!__sync_lock_test_and_set(&logged, 1)) {
        ALOGI("pthread_mutexattr_settype interposed (caller attr was 0x%lx, type %d)",
              (unsigned long)*attr, type);
    }
    /* PTHREAD_MUTEX_DEFAULT: process-private, no priority inheritance. */
    pthread_mutexattr_init(attr);
    /* Same as bionic: the type lives in the low four bits (MUTEXATTR_TYPE_MASK). */
    *attr = (*attr & ~0x000fL) | type;
    return 0;
}
