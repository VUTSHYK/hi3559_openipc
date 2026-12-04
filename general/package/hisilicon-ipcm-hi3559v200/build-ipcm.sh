#!/usr/bin/env bash
set -euo pipefail
src=$(realpath "$1")
kernel=$(realpath "$2")
cross="$3"
tar -xzf "$src/ipcm.tgz" -C "$src"
cd "$src/ipcm"
make PLATFORM=hi3559v200 CFG=hi3559v200_a7_linux_config KERNEL_ROOT="$kernel" KERNEL_DIR="$kernel" ARCH=arm CROSS_COMPILE="$cross" all
out=out/node_0
test -s "$out/hi_ipcm.ko"
test -s "$out/hi_virt-tty.ko"
# Verify that the IPCM provider exports every IPCM symbol used by virt-tty.
"${cross}nm" "$out/hi_ipcm.ko" | awk '$NF ~ /^__ksymtab_ipcm_vdd_/ {sub(/^__ksymtab_/,"",$NF); print $NF}' | sort -u > ipcm-exports.txt
"${cross}nm" -u "$out/hi_virt-tty.ko" | awk '$NF ~ /^ipcm_vdd_/ {print $NF}' | sort -u > ipcm-required.txt
comm -23 ipcm-required.txt ipcm-exports.txt > ipcm-missing.txt
if test -s ipcm-missing.txt; then
    cat ipcm-missing.txt
    exit 1
fi
