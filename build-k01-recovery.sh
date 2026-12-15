#!/usr/bin/env bash
# K01 recovery kernel, without the optional SU integration.
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"
out=$(realpath -m "${1:-out-k01}")
export ARCH=arm64 SUBARCH=arm64 HOSTCFLAGS=-fcommon
export LOCALVERSION=
export CROSS_COMPILE=${CROSS_COMPILE:-aarch64-linux-android-}
test -f drivers/kernelsu/Kconfig || git submodule update --init KernelSU
make O="$out" yuxin_defconfig
scripts/config --file "$out/.config" -d KSU -d KSU_MANUAL_HOOK
make O="$out" olddefconfig
make O="$out" -j"${JOBS:-$(nproc)}"
grep -Fx "3.18.140-xiecore" "$out/include/config/kernel.release"
grep -Fx 'CONFIG_ARCH_MTK_PROJECT="k37mv1_64_yuxin"' "$out/.config"
grep -Fx 'CONFIG_MTK_YUXIN_SPI_COMPOSITION=y' "$out/.config"
grep -Fx 'CONFIG_TOUCHSCREEN_FT6X36_READBACK=y' "$out/.config"
sha256sum "$out/arch/arm64/boot/Image.gz-dtb"
