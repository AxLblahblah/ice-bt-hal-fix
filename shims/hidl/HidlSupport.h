#pragma once
#include <cstddef>
#include <cstring>

namespace android {
namespace hardware {

inline void configureRpcThreadpool(size_t, bool) {}
inline void joinRpcThreadpool() {}

}  // namespace hardware
}  // namespace android
