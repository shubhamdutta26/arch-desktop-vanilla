#!/usr/bin/env bash
set -Eeuo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
cd "$ROOT"
TMP=$(mktemp -d)
trap 'rm -rf -- "$TMP"' EXIT
export HOME="$TMP/home" XDG_STATE_HOME="$TMP/state"
mkdir -p "$HOME"
passed=0
pass() {
    printf 'PASS: %s\n' "$1"
    passed=$((passed + 1))
}
fail() {
    printf 'FAIL: %s\n' "$1" >&2; exit 1
}
expect_failure() {
    if "$@" >"$TMP/failure.out" 2>&1; then fail "unexpected success: $*"; fi
}
for script in install.sh modules/*.sh tests/*.sh; do bash -n "$script"; done
pass 'Bash syntax'
if command -v shellcheck >/dev/null 2>&1; then
    shellcheck -x install.sh modules/*.sh tests/*.sh
    pass 'ShellCheck'
else
    printf 'SKIP: ShellCheck not installed\n'
fi
help_output=$(bash install.sh --help)
grep -q 'Phase 2' <<<"$help_output"
pass 'help'
[[ $(bash install.sh --version) == 0.2.0-dev ]]
pass 'version'
bash install.sh --plan >"$TMP/plan.out"
grep -q 'noctalia-greeter' "$TMP/plan.out"
grep -q 'alacritty' "$TMP/plan.out"
grep -q 'brave-bin' "$TMP/plan.out"
if grep -Eq '^  (kitty|brave-debloater|hyprpolkitagent|tuigreet|sddm|gdm|lightdm|hyprlock)$' "$TMP/plan.out"; then
    fail 'excluded package in plan'
fi
[[ ! -e $XDG_STATE_HOME ]]
pass 'plan is non-mutating and honors exclusions'
expect_failure bash install.sh --unknown
pass 'unknown argument rejected'
expect_failure bash install.sh --plan --check
pass 'multiple arguments rejected'
expect_failure bash install.sh --install
grep -q 'not implemented' "$TMP/failure.out"
pass 'full installation unavailable'
expect_failure bash install.sh --install-desktop --plan
pass 'mutating action cannot be combined with plan'
mkdir "$TMP/manifests"
cp packages/*.txt "$TMP/manifests/"
# shellcheck source=modules/common.sh
source "$ROOT/modules/common.sh"
# shellcheck source=modules/manifests.sh
source "$ROOT/modules/manifests.sh"
# shellcheck source=modules/preflight.sh
source "$ROOT/modules/preflight.sh"
validate_manifests "$TMP/manifests" >/dev/null
pass 'valid manifests'
printf 'hyprland\n' >>"$TMP/manifests/aur.txt"
expect_failure bash -c 'source modules/common.sh; source modules/manifests.sh; validate_manifests "$1"' _ "$TMP/manifests"
grep -q 'Duplicate package' "$TMP/failure.out"
pass 'duplicate rejected'
cp packages/aur.txt "$TMP/manifests/aur.txt"
printf '%s\n' '--noconfirm' >>"$TMP/manifests/aur.txt"
expect_failure bash -c 'source modules/common.sh; source modules/manifests.sh; validate_manifests "$1"' _ "$TMP/manifests"
grep -q 'Invalid package' "$TMP/failure.out"
pass 'option injection rejected'
rm "$TMP/manifests/aur.txt"
expect_failure bash -c 'source modules/common.sh; source modules/manifests.sh; validate_manifests "$1"' _ "$TMP/manifests"
grep -q 'Missing manifest' "$TMP/failure.out"
pass 'missing manifest rejected'
printf 'ID=arch\n' >"$TMP/os"
is_arch "$TMP/os"
printf 'ID="arch"\n' >"$TMP/os"
is_arch "$TMP/os"
printf 'ID=ubuntu\nID_LIKE=arch\n' >"$TMP/os"
if is_arch "$TMP/os"; then fail 'non-Arch detected as Arch'; fi
pass 'OS fixture detection'
init_log
log 'test message' >/dev/null
[[ $(stat -c %a "$LOG_FILE") == 600 ]]
[[ $(stat -c %a "$(dirname "$LOG_FILE")") == 700 ]]
grep -q 'test message' "$LOG_FILE"
first_log=$LOG_FILE
init_log
[[ $LOG_FILE != "$first_log" ]]
pass 'private unique logs'
if ((EUID == 0)); then
    expect_failure bash install.sh --check
    grep -q 'not root' "$TMP/failure.out"
    pass 'root execution rejected'
elif ! is_arch /etc/os-release; then
    expect_failure bash install.sh --check
    grep -q 'Arch Linux installation is required' "$TMP/failure.out"
    pass 'non-Arch check rejected'
fi
# shellcheck source=modules/hyprland.sh
source "$ROOT/modules/hyprland.sh"
# shellcheck source=modules/desktop.sh
source "$ROOT/modules/desktop.sh"
render_hyprland tests/fixtures/hyprland.lua config/hypr/integration.lua "$TMP/hyprland.lua"
grep -Fq 'local terminal = "alacritty"' "$TMP/hyprland.lua"
grep -Fq 'noctalia msg panel-toggle session' "$TMP/hyprland.lua"
grep -Fq 'noctalia msg panel-toggle launcher' "$TMP/hyprland.lua"
grep -Fq 'hl.exec_cmd("noctalia")' "$TMP/hyprland.lua"
grep -Fq 'gaps_in = 5' "$TMP/hyprland.lua"
if grep -Eq 'kitty|dolphin|hyprlauncher|hyprshutdown' "$TMP/hyprland.lua"; then fail 'alternate app retained'; fi
pass 'upstream default config integration'
expect_failure render_hyprland /dev/null config/hypr/integration.lua "$TMP/invalid.lua"
pass 'unexpected upstream template rejected'
grep -Fxq 'polkit_agent = true' config/noctalia/arch-desktop.toml
grep -Fxq 'setup_wizard_enabled = false' config/noctalia/arch-desktop.toml
grep -Fxq 'command = "/usr/bin/noctalia-greeter-session"' config/greetd/config.toml
if grep -q 'initial_session' config/greetd/config.toml; then fail 'autologin configured'; fi
pass 'native agent, greeter and no autologin'
phase2_guard_user "$HOME/.config" "$TMP/desktop-state"
mkdir -p "$HOME/.config/hypr"
printf 'personal config\n' >"$HOME/.config/hypr/hyprland.lua"
expect_failure bash -c 'ROOT=$1; source modules/common.sh; source modules/desktop.sh; phase2_guard_user "$HOME/.config" "$2"' _ "$ROOT" "$TMP/desktop-state"
grep -q 'unmanaged Hyprland' "$TMP/failure.out"
grep -Fxq 'personal config' "$HOME/.config/hypr/hyprland.lua"
pass 'existing unmanaged config protected'
printf '\n%d checks passed.\n' "$passed"
