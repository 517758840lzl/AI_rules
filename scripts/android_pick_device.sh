#!/usr/bin/env bash
# Resolve adb + prefer a physical Android device over the emulator.
set -euo pipefail

resolve_adb() {
  if command -v adb >/dev/null 2>&1; then
    command -v adb
    return 0
  fi
  if [[ -n "${ANDROID_HOME:-}" && -x "${ANDROID_HOME}/platform-tools/adb" ]]; then
    echo "${ANDROID_HOME}/platform-tools/adb"
    return 0
  fi
  if [[ -x "${HOME}/Library/Android/sdk/platform-tools/adb" ]]; then
    echo "${HOME}/Library/Android/sdk/platform-tools/adb"
    return 0
  fi
  return 1
}

pick_android_serial() {
  local adb_bin="$1"
  local line serial state
  local physical=()
  local emulators=()

  while IFS= read -r line; do
    [[ -z "${line}" ]] && continue
    serial="${line%%[[:space:]]*}"
    state="${line##*[[:space:]]}"
    [[ "${state}" != "device" ]] && continue
    if [[ "${serial}" == emulator-* ]]; then
      emulators+=("${serial}")
    else
      physical+=("${serial}")
    fi
  done < <("${adb_bin}" devices | tail -n +2)

  if ((${#physical[@]} > 0)); then
    printf '%s\n' "${physical[0]}"
    return 0
  fi
  if ((${#emulators[@]} > 0)); then
    printf '%s\n' "${emulators[0]}"
    return 0
  fi
  return 1
}

resolve_scrcpy() {
  if command -v scrcpy >/dev/null 2>&1; then
    command -v scrcpy
    return 0
  fi

  local arch dir
  arch="$(uname -m)"
  for dir in \
    "${HOME}/tools/scrcpy-macos-${arch}-v4.1" \
    "${HOME}/tools/scrcpy-macos-${arch}-v4.0" \
    "${HOME}/tools/scrcpy"; do
    if [[ -x "${dir}/scrcpy" ]]; then
      echo "${dir}/scrcpy"
      return 0
    fi
  done
  return 1
}

print_scrcpy_install_help() {
  cat >&2 <<'EOF'
scrcpy is not installed.

Option A — no Homebrew (recommended):
  cd /Users/flynn/Desktop/sourceCode/bd_-taka-flash
  ./scripts/install_scrcpy_macos.sh

Option B — install Homebrew first, then:
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  brew install scrcpy

Manual download:
  https://github.com/Genymobile/scrcpy/releases
EOF
}

# SCRCPY_MAX_SIZE=0 (default) keeps native phone resolution; set 1920 to cap width/height.
# SCRCPY_VIDEO_BIT_RATE=16M (default) — raise to 24M if still soft on Retina Mac.
run_scrcpy_mirror() {
  local serial="$1"
  local scrcpy_bin="$2"
  local background="${3:-0}"
  local max_size="${SCRCPY_MAX_SIZE:-0}"
  local bit_rate="${SCRCPY_VIDEO_BIT_RATE:-16M}"
  local -a args=(
    -s "${serial}"
    --window-title "Taka Flash — ${serial}"
    --video-bit-rate="${bit_rate}"
  )
  if [[ "${max_size}" != "0" ]]; then
    args+=(--max-size "${max_size}")
  fi
  if [[ "${background}" == "1" ]]; then
    "${scrcpy_bin}" "${args[@]}" &
  else
    exec "${scrcpy_bin}" "${args[@]}"
  fi
}
