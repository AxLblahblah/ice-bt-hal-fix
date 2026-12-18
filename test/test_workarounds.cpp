#include <cassert>
#include <cstdio>
#include <vector>
#include "firmware_workarounds.h"

bool g_test_spurious_enabled = false;

using aidl::android::hardware::bluetooth::impl::FirmwareWorkarounds;

static const uint16_t LE_CREATE_CONNECTION = 0x200D;
static const uint16_t HCI_RESET = 0x0C03;

static std::vector<uint8_t> cmd(uint16_t opcode) {
  return {static_cast<uint8_t>(opcode & 0xff), static_cast<uint8_t>(opcode >> 8), 0x00, 0xAA};
}
static std::vector<uint8_t> complete(uint16_t opcode, uint8_t status) {
  return {0x0E, 0x04, 0x01, static_cast<uint8_t>(opcode & 0xff),
          static_cast<uint8_t>(opcode >> 8), status};
}
static std::vector<uint8_t> status_ev(uint16_t opcode, uint8_t status) {
  return {0x0F, 0x04, status, 0x01, static_cast<uint8_t>(opcode & 0xff),
          static_cast<uint8_t>(opcode >> 8)};
}

int main() {
  // 1. Disabled (prop unset): everything passes through.
  {
    FirmwareWorkarounds w;
    assert(w.HandleEvent(complete(LE_CREATE_CONNECTION, 0x0C)).has_value());
  }
  printf("1. passthrough when disabled OK\n");

  g_test_spurious_enabled = true;
  // 2. Controller never saw LE_CREATE_CONNECTION: spurious complete -> dropped.
  {
    FirmwareWorkarounds w;
    assert(!w.HandleEvent(complete(LE_CREATE_CONNECTION, 0x0C)).has_value());
  }
  printf("2. drop synthesized complete OK\n");

  // 3. Host sent LE_CREATE_CONNECTION, complete is its first (violating) response
  //    -> rewritten into Command Status with same status.
  {
    FirmwareWorkarounds w;
    w.OnCommand(cmd(LE_CREATE_CONNECTION).data(), 4);
    auto out = w.HandleEvent(complete(LE_CREATE_CONNECTION, 0x0C));
    assert(out.has_value());
    assert(*out == status_ev(LE_CREATE_CONNECTION, 0x0C));
  }
  printf("3. rewrite complete->status OK\n");

  // 4. Host sent LE_CREATE_CONNECTION and got a normal Command Status; a later
  //    stale complete must be dropped.
  {
    FirmwareWorkarounds w;
    w.OnCommand(cmd(LE_CREATE_CONNECTION).data(), 4);
    assert(w.HandleEvent(status_ev(LE_CREATE_CONNECTION, 0x00)).has_value());
    assert(!w.HandleEvent(complete(LE_CREATE_CONNECTION, 0x00)).has_value());
  }
  printf("4. drop stale duplicate complete OK\n");

  // 5. HCI_RESET resets tracking: complete after reset dropped again.
  {
    FirmwareWorkarounds w;
    w.OnCommand(cmd(LE_CREATE_CONNECTION).data(), 4);
    w.OnCommand(cmd(HCI_RESET).data(), 4);
    assert(!w.HandleEvent(complete(LE_CREATE_CONNECTION, 0x00)).has_value());
  }
  printf("5. reset clears tracking OK\n");

  // 6. Unrelated events untouched.
  {
    FirmwareWorkarounds w;
    auto le_meta = std::vector<uint8_t>{0x3E, 0x13, 0x01, 0x00, 0x01, 0x02, 0x03};
    auto out = w.HandleEvent(le_meta);
    assert(out.has_value() && *out == le_meta);
  }
  printf("6. unrelated events untouched OK\n");

  printf("ALL TESTS PASSED\n");
  return 0;
}
