#!/usr/bin/env bash
set -euo pipefail
src=$(realpath "$1")
kernel=$(realpath "$2")
cross="$3"
sdk=$(realpath "$4")
mkdir -p "$src/osdrv/components/ipcm" "$src/osdrv/opensource/kernel"
cp "$src/ipcm.tgz" "$src/osdrv/components/ipcm/"
cp "$sdk/osdrv/osdrv_mem_cfg.sh" "$src/osdrv/"
ln -sfn "$kernel" "$src/osdrv/opensource/kernel/linux-4.9.y"
cd "$src/osdrv"
tar -xzf components/ipcm/ipcm.tgz -C components/ipcm
bash ./osdrv_mem_cfg.sh ipcm hi3559v200
cd components/ipcm/ipcm
# Trace vendor preparation to expose any remaining path dependency.
test -f arch/hi3559v200/configs/hi3559v200_a7_linux_config
# Vendor script derives its base path from invocation; use an absolute path.
# Make invokes the script again; normalize its base directory explicitly.
sed -i '/^[[:space:]]*top_dir=/c\top_dir=$(pwd)' makeprepare.sh
sed -i '/^[[:space:]]*config_file=/c\config_file="$PWD/arch/$2/configs/$1"' makeprepare.sh
# Avoid inherited Buildroot make flags in the standalone vendor build.
unset MAKEFLAGS MFLAGS MAKEOVERRIDES
bash -x ./makeprepare.sh hi3559v200_a7_linux_config hi3559v200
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
