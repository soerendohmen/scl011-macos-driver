#!/usr/bin/env bash
set -euo pipefail

readonly UPSTREAM_REPOSITORY="https://github.com/LudovicRousseau/CCID.git"
readonly UPSTREAM_COMMIT="5da2b4c8de069d0159b820345ae73e77c3b7fd15"
readonly BUNDLE_NAME="ifd-ccid-scl011legacy.bundle"

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
project_dir="$(cd -- "$script_dir/.." && pwd)"
output_dir="${1:-$project_dir/dist}"

fail() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

[[ "$(uname -s)" == "Darwin" ]] || fail "This driver can only be built on macOS."
case "$(uname -m)" in
  arm64|x86_64) ;;
  *) fail "Unsupported Mac architecture: $(uname -m)" ;;
esac

for command_name in git meson pkg-config flex perl cc codesign; do
  command -v "$command_name" >/dev/null || fail "Missing tool: $command_name"
done

pkg-config --exists libusb-1.0 || fail "Missing libusb-1.0 development files. Install them with: brew install libusb"

build_root="$(mktemp -d "${TMPDIR:-/tmp}/scl011-build.XXXXXX")"
trap 'rm -rf -- "$build_root"' EXIT

source_dir="$build_root/CCID"
build_dir="$build_root/build"
stage_dir="$build_root/stage"
pkgconfig_dir="$build_root/pkgconfig"
mkdir -p "$source_dir" "$pkgconfig_dir" "$output_dir"

git -C "$source_dir" init -q
git -C "$source_dir" remote add origin "$UPSTREAM_REPOSITORY"
git -C "$source_dir" fetch -q --depth 1 origin "$UPSTREAM_COMMIT"
git -C "$source_dir" checkout -q --detach FETCH_HEAD
git -C "$source_dir" apply "$project_dir/patches/scl011-legacy.patch"

cat >"$pkgconfig_dir/libpcsclite.pc" <<EOF
prefix=/System/Library/Frameworks
exec_prefix=\${prefix}
libdir=\${prefix}
includedir=$source_dir/MacOSX
usbdropdir=/usr/local/libexec/SmartCardServices/drivers
serialconfdir=/etc/reader.conf.d

Name: libpcsclite
Description: macOS PCSC framework for the SCL011 community build
Version: 1.9.9
Libs: -framework PCSC
Cflags: -I\${includedir}
EOF

brew_prefix="$(brew --prefix 2>/dev/null || true)"
pkg_config_path="$pkgconfig_dir"
if [[ -n "$brew_prefix" ]]; then
  pkg_config_path="$pkg_config_path:$brew_prefix/lib/pkgconfig:$brew_prefix/share/pkgconfig"
fi

PKG_CONFIG_PATH="$pkg_config_path" meson setup "$build_dir" "$source_dir" \
  -Dudev-rules=false \
  -Dpcsclite=false \
  -Dclass=false \
  -Dextra_bundle_id=scl011legacy \
  -Dos_log=true \
  -Dcomposite-as-multislot=true

meson compile -C "$build_dir"
DESTDIR="$stage_dir" meson install -C "$build_dir"

built_bundle="$stage_dir/usr/local/libexec/SmartCardServices/drivers/$BUNDLE_NAME"
[[ -d "$built_bundle" ]] || fail "The expected driver bundle was not built."

codesign --force --sign - --timestamp=none "$built_bundle"
rm -rf -- "$output_dir/$BUNDLE_NAME"
ditto "$built_bundle" "$output_dir/$BUNDLE_NAME"

printf '\nBuilt driver: %s\n' "$output_dir/$BUNDLE_NAME"
file "$output_dir/$BUNDLE_NAME/Contents/MacOS/libccid.dylib"
codesign --verify --verbose=2 "$output_dir/$BUNDLE_NAME"
