#!/usr/bin/env bash
# Capture only portable preferences; never modify the running desktop.
set -Eeuo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
exec python3 "$ROOT/scripts/capture-desktop.py" "$@"
