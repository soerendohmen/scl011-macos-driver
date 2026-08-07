#!/usr/bin/env bash
set -euo pipefail

readonly DRIVER_BUNDLE="/usr/local/libexec/SmartCardServices/drivers/ifd-ccid-scl011legacy.bundle"

if [[ ! -e "$DRIVER_BUNDLE" ]]; then
  printf 'The SCL011 community driver is not installed.\n'
  exit 0
fi

printf 'Removing %s\n' "$DRIVER_BUNDLE"
sudo rm -rf -- "$DRIVER_BUNDLE"
printf 'Removed. Unplug and reconnect the reader.\n'
