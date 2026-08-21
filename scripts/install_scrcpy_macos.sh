#!/usr/bin/env bash
# Download official scrcpy for macOS (no Homebrew required).
set -euo pipefail

VERSION="${SCRCPY_VERSION:-v4.1}"
ARCH="$(uname -m)"
case "${ARCH}" in
  arm64) ASSET="scrcpy-macos-aarch64-${VERSION}.tar.gz" ;;
  x86_64) ASSET="scrcpy-macos-x86_64-${VERSION}.tar.gz" ;;
  *)
    echo "Unsupported Mac architecture: ${ARCH}" >&2
    exit 1
    ;;
esac

INSTALL_DIR="${HOME}/tools/scrcpy-macos-${ARCH}-${VERSION}"
TARBALL="${HOME}/tools/${ASSET}"
URL="https://github.com/Genymobile/scrcpy/releases/download/${VERSION}/${ASSET}"
EXTRACTED_DIR="${HOME}/tools/scrcpy-macos-${ARCH}-${VERSION}"

mkdir -p "${HOME}/tools"

if [[ -x "${EXTRACTED_DIR}/scrcpy" ]]; then
  echo "scrcpy already installed at ${EXTRACTED_DIR}/scrcpy"
  "${EXTRACTED_DIR}/scrcpy" --version
  exit 0
fi

echo "Downloading ${URL} ..."
curl -fL --retry 3 --retry-delay 2 -o "${TARBALL}" "${URL}"

echo "Extracting to ${HOME}/tools ..."
tar -xzf "${TARBALL}" -C "${HOME}/tools"

if [[ ! -x "${EXTRACTED_DIR}/scrcpy" ]]; then
  echo "Install failed: scrcpy binary missing in ${EXTRACTED_DIR}" >&2
  exit 1
fi

echo ""
echo "Installed: ${EXTRACTED_DIR}/scrcpy"
"${EXTRACTED_DIR}/scrcpy" --version
echo ""
echo "Run mirror:"
echo "  cd /Users/flynn/Desktop/sourceCode/bd_-taka-flash"
echo "  ./scripts/android_mirror.sh"
