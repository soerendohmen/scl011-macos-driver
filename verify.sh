#!/usr/bin/env bash
set -euo pipefail

project_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
probe_binary="$(mktemp "${TMPDIR:-/tmp}/scl011-probe.XXXXXX")"
trap 'rm -f -- "$probe_binary"' EXIT

cc -Wall -Wextra -Werror -framework PCSC \
  "$project_dir/src/pcsc_probe.c" -o "$probe_binary"

"$probe_binary"
