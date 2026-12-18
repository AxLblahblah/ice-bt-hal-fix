#pragma once

#include <sys/system_properties.h>

#ifndef PROPERTY_VALUE_MAX
#define PROPERTY_VALUE_MAX 92
#endif

inline int property_get(const char* key, char* value, const char* default_value) {
  int len = __system_property_get(key, value);
  if (len <= 0 && default_value != nullptr) {
    len = static_cast<int>(strlen(default_value));
    strcpy(value, default_value);
  }
  return len;
}

inline bool property_get_bool(const char* key, bool default_value) {
  char buf[PROPERTY_VALUE_MAX] = {0};
  int len = __system_property_get(key, buf);
  if (len == 1) {
    if (buf[0] == '0' || buf[0] == 'n') return false;
    if (buf[0] == '1' || buf[0] == 'y') return true;
  } else if (len > 1) {
    if (strcmp(buf, "false") == 0 || strcmp(buf, "no") == 0 ||
        strcmp(buf, "off") == 0) {
      return false;
    }
    if (strcmp(buf, "true") == 0 || strcmp(buf, "yes") == 0 ||
        strcmp(buf, "on") == 0) {
      return true;
    }
  }
  return default_value;
}
