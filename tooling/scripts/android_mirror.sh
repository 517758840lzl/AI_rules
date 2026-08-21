#!/usr/bin/env bash
# Mirror a connected Android device to the Mac (requires scrcpy).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=android_pick_device.sh
source "${ROOT}/scripts/android_pick_device.sh"

ADB="$(resolve_adb)" || {
  echo "adb not found. Install Android platform-tools or set ANDROID_HOME." >&2
  exit 1
}

SCRCPY="$(resolve_scrcpy)" || {
  print_scrcpy_install_help
  exit 1
}

SERIAL="$(pick_android_serial "${ADB}")" || {
  echo "No Android device in 'device' state. Enable USB debugging and run: adb devices" >&2
  exit 1
}

echo "Mirroring ${SERIAL} (native resolution, ${SCRCPY_VIDEO_BIT_RATE:-16M} bitrate)"
echo "Tip: double-click scrcpy window for fullscreen; SCRCPY_VIDEO_BIT_RATE=24M for sharper"
export ADB="${ADB}"
run_scrcpy_mirror "${SERIAL}" "${SCRCPY}" 0
