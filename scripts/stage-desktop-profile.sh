#!/usr/bin/env bash
# Build a private, disposable profile tree; never deploy to the live desktop.
set -Eeuo pipefail
umask 077
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
PROFILE=$ROOT/profiles/personal
if (( $# != 0 )); then
    printf 'Usage: bash scripts/stage-desktop-profile.sh\n' >&2
    exit 2
fi
stage=$(mktemp -d "${TMPDIR:-/tmp}/arch-desktop-profile.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
mkdir -p "$stage/hypr/arch-desktop" "$stage/noctalia"
cp -R -- "$PROFILE/hyprland/." "$stage/hypr/"
for module in integration applications services; do
    install -m 600 -- "$ROOT/config/hypr/$module.lua" "$stage/hypr/arch-desktop/$module.lua"
done
install -m 600 -- "$PROFILE/noctalia/config.toml" "$stage/noctalia/config.toml"
install -m 600 -- "$ROOT/config/noctalia/arch-desktop.toml" "$stage/noctalia/arch-desktop.toml"
trap - EXIT
printf '%s\n' "$stage"
