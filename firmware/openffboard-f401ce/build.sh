#!/usr/bin/env bash
# Rebuilds the OpenFFBoard firmware for the WeAct Black Pill STM32F401CEU6.
#
# 1. Fetches OpenFFBoard at the commit the patch was made against
# 2. Applies the F401CE_BLACKPILL target patch
# 3. Copies the HAL/FreeRTOS libraries from the F411RE target and the F401 CMSIS header
# 4. Builds with make (needs arm-none-eabi-gcc in PATH, or GCC_PATH=/path/to/bin)
#
# Usage: ./build.sh [work_dir]     (default: ./OpenFFBoard)
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
WORK="${1:-$HERE/OpenFFBoard}"
UPSTREAM="https://github.com/Ultrawipf/OpenFFBoard.git"
BASE_COMMIT="160af9107db2606150f01586d6c092b6be065d7c"
T="Firmware/Targets/F401CE_BLACKPILL"

if [ ! -d "$WORK/.git" ]; then
  git init -q "$WORK"
  git -C "$WORK" remote add origin "$UPSTREAM"
fi
git -C "$WORK" fetch -q --depth 1 origin "$BASE_COMMIT"
git -C "$WORK" checkout -q -f "$BASE_COMMIT"
git -C "$WORK" clean -qfd

git -C "$WORK" apply --whitespace=nowarn "$HERE/f401ce_blackpill.patch"
cp -r "$WORK/Firmware/Targets/F411RE/Drivers" "$WORK/$T/"
cp -r "$WORK/Firmware/Targets/F411RE/Middlewares" "$WORK/$T/"
cp "$HERE/target-extra/stm32f401xe.h" "$WORK/$T/Drivers/CMSIS/Device/ST/STM32F4xx/Include/"

make -C "$WORK/Firmware" -j"$(nproc 2>/dev/null || echo 4)" MCU_TARGET=F401CE_BLACKPILL ${GCC_PATH:+GCC_PATH="$GCC_PATH"}
echo
echo "Firmware: $WORK/Firmware/build/OpenFFBoard_F401CE_BLACKPILL.hex"
