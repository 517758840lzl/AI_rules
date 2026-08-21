#!/usr/bin/env bash
# Start scrcpy mirror, then flutter run on the physical Android device.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=android_pick_device.sh
source "${ROOT}/scripts/android_pick_device.sh"

ADB="$(resolve_adb)" || {
  echo "adb not found. Install Android platform-tools or set ANDROID_HOME." >&2
  exit 1
}

if ! command -v flutter >/dev/null 2>&1; then
  echo "flutter not found in PATH." >&2
  exit 1
fi

SERIAL="$(pick_android_serial "${ADB}")" || {
  echo "No Android device in 'device' state. Enable USB debugging and run: adb devices" >&2
  exit 1
}

if [[ "${SERIAL}" == emulator-* ]]; then
  echo "Warning: only an emulator is connected. Plug in a phone for real-device testing." >&2
fi

SCRCPY_PID=""
cleanup() {
  if [[ -n "${SCRCPY_PID}" ]] && kill -0 "${SCRCPY_PID}" 2>/dev/null; then
    kill "${SCRCPY_PID}" 2>/dev/null || true
  fi
}
trap cleanup EXIT INT TERM

SCRCPY=""
if SCRCPY="$(resolve_scrcpy)"; then
  echo "Starting scrcpy for ${SERIAL} (native resolution)..."
  export ADB="${ADB}"
  run_scrcpy_mirror "${SERIAL}" "${SCRCPY}" 1
  SCRCPY_PID=$!
  sleep 1
else
  print_scrcpy_install_help
  echo ""
  echo "Continuing without mirror — flutter will still run on the device."
fi

cd "${ROOT}"
echo "Running flutter on ${SERIAL}..."
exec flutter run -d "${SERIAL}" "$@"
