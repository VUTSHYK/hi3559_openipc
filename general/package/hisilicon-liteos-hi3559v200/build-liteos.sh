#!/usr/bin/env bash
set -euo pipefail
SDK=$(realpath "$1")
out=$(realpath -m "$2")
mkdir -p "$out/lib" "$out/include"
platform="$SDK/osdrv/platform"
test -f "$platform/liteos/config.mk" || tar -xzf "$platform/liteos.tgz" -C "$platform"
(cd "$SDK/osdrv"; bash ./osdrv_mem_cfg.sh liteos hi3559v200)
cd "$platform/liteos"
cp tools/build/config/hi3559v200_defconfig .config
make IRQ_BIND=liteos -j2
args=(SDK_ROOT="$SDK" MIDDLEWARE_DIR="$SDK/middleware" HIARCH=hi3559v200 MAPI_CPU_TYPE=dual OSTYPE=liteos LIBC=glibc CROSS=arm-himix100-linux- CROSS_COMPILE=arm-himix100-linux- REL_LIB="$out/lib" REL_INC="$out/include")
cd "$SDK/middleware/ndk/code/mediaserver"
make -j1 all "${args[@]}" WAYBEAM_OSD_RESERVE_RGN=1 WAYBEAM_OSD_DUAL=1 WAYBEAM_OSD_SERVER=1 WAYBEAM_OSD_AUTO=1 WAYBEAM_OSD_PORT=202 WAYBEAM_OSD_RGN_HANDLE=126
for lib in sharefs ipcm virt-tty; do
  cp "$platform/liteos/sample/sample_osdrv/cortex-a7/lib$lib.a" "$out/lib/"
done
cd "$SDK/middleware/ndk/sample/arch/hi3559v200/HuaweiLite"
make -j1 all "${args[@]}"
test -s LiteOS.bin
cp LiteOS LiteOS.bin LiteOS.map "$out/"
arm-himix100-linux-readelf -h "$out/LiteOS"
sha256sum "$out/LiteOS.bin"
