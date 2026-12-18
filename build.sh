#!/usr/bin/env bash
# Build the patched android.hardware.bluetooth-service.mediatek for the ice
# Magisk module (Redmi A1/A1+, LOS 22.2) and package the module zip.
#
# Sources are fetched from pinned upstream commits; the HAL fix is applied as
# patches/0001-*.patch so the CI binary always matches the ROM tree sources.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
WORK="${WORK_DIR:-$ROOT/.build}"
OUT="$ROOT/out"
API=35

# Pinned upstream sources ------------------------------------------------------
MTK_REPO="https://github.com/Jagatg/android_hardware_mediatek"
MTK_REF="5045ba56f0a1e579f807cd3e1b2c1003c5ab4bd2"   # branch 17.0
HWIF_REPO="https://github.com/LineageOS/android_hardware_interfaces"
HWIF_REF="722793b7c3188e0debfa44c30948082a35dbbd0d"  # branch lineage-22.2
NDK_VER="android-ndk-r27c"
AIDL_REF="refs/tags/android-15.0.0_r1"

mkdir -p "$WORK" "$OUT"

# Toolchain --------------------------------------------------------------------
NDK_DIR="${NDK_DIR:-$WORK/$NDK_VER}"
if [ ! -d "$NDK_DIR" ]; then
  echo ">> Downloading $NDK_VER"
  curl -sfL -o "$WORK/ndk.zip" "https://dl.google.com/android/repository/$NDK_VER-linux.zip"
  unzip -q "$WORK/ndk.zip" -d "$WORK"
fi
TOOLCHAIN="$NDK_DIR/toolchains/llvm/prebuilt/linux-x86_64/bin"
CC="$TOOLCHAIN/armv7a-linux-androideabi${API}-clang++"
STRIP="$TOOLCHAIN/llvm-strip"
READELF="$TOOLCHAIN/llvm-readelf"

AIDL="${AIDL:-$WORK/aidl}"
if [ ! -x "$AIDL" ]; then
  echo ">> Downloading aidl ($AIDL_REF)"
  curl -sfL "https://android.googlesource.com/platform/prebuilts/build-tools/+/$AIDL_REF/linux-x86/bin/aidl?format=TEXT" | base64 -d > "$AIDL"
  curl -sfL "https://android.googlesource.com/platform/prebuilts/build-tools/+/$AIDL_REF/linux-x86/lib64/libc++.so?format=TEXT" | base64 -d > "$WORK/libc++.so"
  chmod +x "$AIDL" "$WORK/libc++.so"
fi
aidl() { LD_LIBRARY_PATH="$(dirname "$AIDL")" "$AIDL" "$@"; }

# Sources ----------------------------------------------------------------------
HAL_SRC="$WORK/android_hardware_mediatek"
HWIF_SRC="$WORK/android_hardware_interfaces"
[ -d "$HAL_SRC" ] || git clone --quiet --depth 1 "$MTK_REPO" "$HAL_SRC"
git -C "$HAL_SRC" fetch --quiet --depth 1 origin "$MTK_REF"
git -C "$HAL_SRC" checkout --quiet --force "$MTK_REF"
git -C "$HAL_SRC" clean -qfd
[ -d "$HWIF_SRC" ] || git clone --quiet --depth 1 "$HWIF_REPO" "$HWIF_SRC"
git -C "$HWIF_SRC" fetch --quiet --depth 1 origin "$HWIF_REF"
git -C "$HWIF_SRC" checkout --quiet --force "$HWIF_REF"
git -C "$HWIF_SRC" clean -qfd

echo ">> Applying HAL patch"
git -C "$HAL_SRC" apply --check "$ROOT"/patches/*.patch
git -C "$HAL_SRC" apply "$ROOT"/patches/*.patch

# AIDL generation --------------------------------------------------------------
echo ">> Generating AIDL (ndk backend)"
rm -rf "$WORK/gen" && mkdir -p "$WORK/gen"
aidl --lang=ndk --structured --stability=vintf \
  -I "$HWIF_SRC/bluetooth/aidl" \
  -h "$WORK/gen" -o "$WORK/gen" \
  "$HWIF_SRC"/bluetooth/aidl/android/hardware/bluetooth/*.aidl

# Unit test (host) -------------------------------------------------------------
echo ">> Running unit tests"
g++ -std=c++17 -Wall -Wextra -Wno-unused-parameter \
  -I "$HAL_SRC/aidl/bluetooth" -I "$ROOT/test" -I "$ROOT/shims" \
  -o "$WORK/test_workarounds" "$ROOT/test/test_workarounds.cpp" \
  "$HAL_SRC/aidl/bluetooth/firmware_workarounds.cc"
"$WORK/test_workarounds"

# libbinder_ndk link stub (real lib is on the device) --------------------------
"$TOOLCHAIN/clang++" -shared -fPIC -O0 -I "$ROOT/shims" --target=armv7a-linux-androideabi35 -Wl,-soname,libbinder_ndk.so \
  -o "$WORK/libbinder_ndk.so" "$ROOT/stubs/libbinder_ndk_stub.cpp"

# HAL binary -------------------------------------------------------------------
echo ">> Building android.hardware.bluetooth-service.mediatek (arm32)"
CXXFLAGS=(
  -std=c++17 -O2 -Wall -Wextra -Wno-unused-parameter -Wno-macro-redefined
  -fPIC -fvisibility=hidden -ffunction-sections -fdata-sections
  -I "$HAL_SRC/aidl/bluetooth"
  -I "$HWIF_SRC/bluetooth/hci"
  -I "$HWIF_SRC/bluetooth/async"
  -I "$WORK/gen"
  -I "$ROOT/shims"
  -include unistd.h
  -include log/log.h
)
SRCS=(
  "$HAL_SRC/aidl/bluetooth/service.cpp"
  "$HAL_SRC/aidl/bluetooth/BluetoothHci.cpp"
  "$HAL_SRC/aidl/bluetooth/vendor_interface.cc"
  "$HAL_SRC/aidl/bluetooth/bluetooth_address.cc"
  "$HAL_SRC/aidl/bluetooth/firmware_workarounds.cc"
  "$HWIF_SRC/bluetooth/hci/h4_protocol.cc"
  "$HWIF_SRC/bluetooth/hci/hci_packetizer.cc"
  "$HWIF_SRC/bluetooth/async/async_fd_watcher.cc"
  "$WORK/gen/android/hardware/bluetooth/IBluetoothHci.cpp"
  "$WORK/gen/android/hardware/bluetooth/IBluetoothHciCallbacks.cpp"
  "$WORK/gen/android/hardware/bluetooth/Status.cpp"
)
"$CC" "${CXXFLAGS[@]}" "${SRCS[@]}" \
  -Wl,--gc-sections -static-libstdc++ \
  -L "$WORK" -lbinder_ndk -llog \
  -o "$OUT/android.hardware.bluetooth-service.mediatek"
"$STRIP" "$OUT/android.hardware.bluetooth-service.mediatek"

"$READELF" -h "$OUT/android.hardware.bluetooth-service.mediatek" | grep -E 'Machine|Type'
"$READELF" -d "$OUT/android.hardware.bluetooth-service.mediatek" | grep NEEDED

# Module zip -------------------------------------------------------------------
echo ">> Packaging module"
rm -rf "$WORK/module" && mkdir -p "$WORK/module/vendor/bin/hw"
cp "$ROOT/module/"* "$WORK/module/"
cp "$OUT/android.hardware.bluetooth-service.mediatek" "$WORK/module/vendor/bin/hw/"
chmod 755 "$WORK/module/vendor/bin/hw/android.hardware.bluetooth-service.mediatek"
( cd "$WORK/module" && zip -qr "$OUT/ice-bt-hal-fix.zip" . )
ls -la "$OUT"
echo ">> Done: $OUT/ice-bt-hal-fix.zip"
