#!/usr/bin/env bash
# Build Android 11 without the optional KernelSU integration.
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"
out=$(realpath -m "${1:-out-lineage}")
export ARCH=arm64 SUBARCH=arm64 HOSTCFLAGS=-fcommon
export LOCALVERSION=
export CROSS_COMPILE=${CROSS_COMPILE:-aarch64-linux-android-}
test -f drivers/kernelsu/Kconfig || git submodule update --init KernelSU
make O="$out" yuxin_defconfig
scripts/config --file "$out/.config" -d KSU -d KSU_MANUAL_HOOK \
  -d MTK_SERIAL_CONSOLE -d MT_PRINTK_UART_CONSOLE -d SERIAL_CORE_CONSOLE \
  -e NAMESPACES -e PID_NS -e NET_NS -e UTS_NS -e IPC_NS \
  -e MEMCG -e MEMCG_SWAP -d PAGE_OWNER -e BPF_SYSCALL \
  -e SECCOMP -e SECCOMP_FILTER -e POSIX_MQUEUE -e SYSVIPC
make O="$out" olddefconfig
for item in NAMESPACES PID_NS NET_NS MEMCG SECCOMP_FILTER TOUCHSCREEN_FT6X36_READBACK MTK_YUXIN_SPI_COMPOSITION; do
  grep -Fx "CONFIG_$item=y" "$out/.config"
done
make O="$out" -j"${JOBS:-$(nproc)}"
! grep -q "^CONFIG_MTK_SERIAL_CONSOLE=y" "$out/.config" || exit 1
grep -Fx "3.18.140-xiecore" "$out/include/config/kernel.release"
sha256sum "$out/arch/arm64/boot/Image.gz-dtb"
