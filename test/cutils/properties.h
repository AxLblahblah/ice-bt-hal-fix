#pragma once
extern bool g_test_spurious_enabled;
inline bool property_get_bool(const char*, bool) { return g_test_spurious_enabled; }
