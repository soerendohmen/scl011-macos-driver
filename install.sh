#!/usr/bin/env bash
set -euo pipefail

readonly BUNDLE_NAME="ifd-ccid-scl011legacy.bundle"
readonly DRIVER_DIRECTORY="/usr/local/libexec/SmartCardServices/drivers"

project_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

fail() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

[[ "$(uname -s)" == "Darwin" ]] || fail "This installer only supports macOS."
command -v brew >/dev/null || fail "Homebrew is required: https://brew.sh"

missing_formulae=()
command -v meson >/dev/null || missing_formulae+=(meson)
command -v pkg-config >/dev/null || missing_formulae+=(pkg-config)
pkg-config --exists libusb-1.0 2>/dev/null || missing_formulae+=(libusb)

if ((${#missing_formulae[@]})); then
  printf 'Installing build dependencies with Homebrew: %s\n' "${missing_formulae[*]}"
  brew install "${missing_formulae[@]}"
fi

"$project_dir/scripts/build-driver.sh" "$project_dir/dist"

bundle_source="$project_dir/dist/$BUNDLE_NAME"
bundle_target="$DRIVER_DIRECTORY/$BUNDLE_NAME"

printf '\nInstalling %s\n' "$bundle_target"
sudo install -d -m 755 "$DRIVER_DIRECTORY"
sudo rm -rf -- "$bundle_target"
sudo ditto "$bundle_source" "$bundle_target"
sudo chown -R root:wheel "$bundle_target"
sudo find "$bundle_target" -type d -exec chmod 755 {} +
sudo chmod 755 "$bundle_target/Contents/MacOS/libccid.dylib"
sudo chmod 644 "$bundle_target/Contents/Info.plist"

codesign --verify --verbose=2 "$bundle_target"

cat <<'EOF'

Installation complete.

1. Unplug the SCL011 reader.
2. Wait five seconds.
3. Plug it in again.
4. Restart AusweisApp if it was already running.
5. Run ./verify.sh to confirm reader and card detection.
EOF
