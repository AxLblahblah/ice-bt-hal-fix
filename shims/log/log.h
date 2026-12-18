#pragma once

#include <android/log.h>

#ifndef LOG_TAG
#define LOG_TAG "android.hardware.bluetooth-service.mediatek"
#endif

#ifndef ALOGV
#define ALOGV(...) __android_log_print(ANDROID_LOG_VERBOSE, LOG_TAG, __VA_ARGS__)
#define ALOGD(...) __android_log_print(ANDROID_LOG_DEBUG, LOG_TAG, __VA_ARGS__)
#define ALOGI(...) __android_log_print(ANDROID_LOG_INFO, LOG_TAG, __VA_ARGS__)
#define ALOGW(...) __android_log_print(ANDROID_LOG_WARN, LOG_TAG, __VA_ARGS__)
#define ALOGE(...) __android_log_print(ANDROID_LOG_ERROR, LOG_TAG, __VA_ARGS__)
#endif

#ifndef LOG_ALWAYS_FATAL
#include <cstdlib>
#define LOG_ALWAYS_FATAL(...)                 \
  do {                                        \
    __android_log_print(ANDROID_LOG_FATAL, LOG_TAG, __VA_ARGS__); \
    abort();                                  \
  } while (0)
#endif

#ifndef LOG_ALWAYS_FATAL_IF
#define LOG_ALWAYS_FATAL_IF(cond, ...)          \
  do {                                          \
    if ((cond)) {                               \
      LOG_ALWAYS_FATAL(__VA_ARGS__);            \
    }                                           \
  } while (0)
#endif

#ifndef ALOG_ASSERT
#define ALOG_ASSERT(cond, ...) LOG_ALWAYS_FATAL_IF(!(cond), __VA_ARGS__)
#endif

#ifndef ALOGE_IF
#define ALOGE_IF(cond, ...) LOG_ALWAYS_FATAL_IF(cond, __VA_ARGS__)
#endif
