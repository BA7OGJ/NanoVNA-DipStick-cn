#!/usr/bin/env bash
# Build the DipStick Lite firmware for the STM32F072 (NanoVNA-H) and check it.
#
#   tools/build_f072.sh              build, then run tools/check_lite.sh
#   tools/build_f072.sh clean        clean first, then build
#   tools/build_f072.sh smith        build with the Smith chart (SMITH=1)
#   tools/build_f072.sh debug        debug build: runtime log over USB (`dtlog`)
#   tools/build_f072.sh flash        build, then flash build/H.bin over DFU
#
#   Options combine: `tools/build_f072.sh debug flash` builds and flashes a
#   debug build.
#
# Environment:
#   DFU_UTIL=/path/to/dfu-util   dfu-util to use (default: first one in PATH)
#   SUDO=sudo                    prefix for the flash command when USB access needs root
set -euo pipefail
cd "$(dirname "$0")/.."

CLEAN=0; SMITH=0; DEBUG=0; FLASH=0
for arg in "$@"; do
  case "$arg" in
    clean) CLEAN=1 ;;
    smith) SMITH=1 ;;
    debug) DEBUG=1 ;;
    flash) FLASH=1 ;;
    -h|--help) sed -n '2,16p' "$0"; exit 0 ;;
    *) echo "unknown option: $arg (try --help)" >&2; exit 2 ;;
  esac
done

# Toolchain check
for tool in arm-none-eabi-gcc arm-none-eabi-size arm-none-eabi-nm make git; do
  command -v "$tool" >/dev/null || { echo "missing tool: $tool" >&2; exit 1; }
done

JOBS=$(nproc 2>/dev/null || echo 2)
MAKE_ARGS=(TARGET=F072)
[ "$SMITH" = 1 ] && MAKE_ARGS+=(SMITH=1)
[ "$DEBUG" = 1 ] && MAKE_ARGS+=(DT_DEBUG=1)

echo "== Firmware version: $(git describe --tags --always --dirty 2>/dev/null || echo unknown)"
[ "$SMITH" = 1 ] && echo "== Variant: Smith chart (SMITH=1)"
[ "$DEBUG" = 1 ] && echo "== Variant: debug log over USB (DT_DEBUG=1)"

# Compile-time defines are not make dependencies: a variant change needs a clean build
if [ "$CLEAN" = 1 ] || [ "$SMITH" = 1 ] || [ "$DEBUG" = 1 ]; then
  echo "== make clean"
  make "${MAKE_ARGS[@]}" clean >/dev/null
fi

echo "== make ${MAKE_ARGS[*]}"
LOG=build/make_f072.log
mkdir -p build
if ! make "${MAKE_ARGS[@]}" -j"$JOBS" >"$LOG" 2>&1; then
  grep -E 'error|Error' "$LOG" | head -40 >&2
  echo "BUILD FAILED (full log: $LOG)" >&2
  exit 1
fi
grep -E 'warning' "$LOG" | sed 's/^/  /' | head -20 || true
echo "Build OK (log: $LOG)"

echo "== Size check"
tools/check_lite.sh build/H.elf

echo "== Output"
ls -l build/H.bin build/H.hex build/H.elf

if [ "$FLASH" = 1 ]; then
  DFU=${DFU_UTIL:-$(command -v dfu-util || true)}
  [ -n "$DFU" ] && [ -x "$DFU" ] || { echo "dfu-util not found: set DFU_UTIL or install dfu-util" >&2; exit 1; }
  if ! lsusb -d 0483:df11 >/dev/null 2>&1; then
    echo "No STM32 DFU device (0483:df11) found. Put the board in DFU mode first." >&2
    exit 1
  fi
  echo "== Flashing build/H.bin with $DFU"
  ${SUDO:-} "$DFU" -d 0483:df11 -a 0 -s 0x08000000:leave -D build/H.bin
  echo "== Flash done (device resets and starts the new firmware)"
fi
