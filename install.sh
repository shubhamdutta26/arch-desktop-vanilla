#!/usr/bin/env bash
set -Eeuo pipefail
umask 077
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
readonly ROOT
# shellcheck source=modules/common.sh
source "$ROOT/modules/common.sh"
# shellcheck source=modules/manifests.sh
source "$ROOT/modules/manifests.sh"
# shellcheck source=modules/preflight.sh
source "$ROOT/modules/preflight.sh"
# shellcheck source=modules/hyprland.sh
source "$ROOT/modules/hyprland.sh"
# shellcheck source=modules/desktop.sh
source "$ROOT/modules/desktop.sh"

# shellcheck source=modules/sources.sh
source "$ROOT/modules/sources.sh"
# shellcheck source=modules/strata.sh
source "$ROOT/modules/strata.sh"
# shellcheck source=modules/brave.sh
source "$ROOT/modules/brave.sh"
# shellcheck source=modules/lazyvim.sh
source "$ROOT/modules/lazyvim.sh"
# shellcheck source=modules/apps.sh
source "$ROOT/modules/apps.sh"

# shellcheck source=modules/hardware.sh
source "$ROOT/modules/hardware.sh"
# shellcheck source=modules/services.sh
source "$ROOT/modules/services.sh"
# shellcheck source=modules/integration.sh
source "$ROOT/modules/integration.sh"

# shellcheck source=modules/security.sh
source "$ROOT/modules/security.sh"
# shellcheck source=modules/workflow.sh
source "$ROOT/modules/workflow.sh"

usage() {
    cat <<'HELP'
Arch Desktop — Phase 6 (0.6.0-dev)
Usage: bash install.sh [--check | --plan | --install | --update | --install-desktop | --install-apps | --install-integration | --install-security | --help | --version]
  --check    Validate manifests and local Arch prerequisites (default).
             Writes only a private user-state log; no sudo or network calls.
  --plan     Display planned components and validate manifests; no log.
  --install-desktop  Install Phase 2 only, on a fresh Arch VM from a TTY.
  --install-apps     Install Phase 3 after Phase 2, before reboot (review pins required).
  --install-integration  Install Phase 4 after Phase 3, before reboot.
  --install-security  Configure Phase 5 after Phase 4, before reboot.
  --update   Full Arch upgrade and current reviewed Brave recipe; installed systems only.
  --help     Show this help.
  --version  Show development version.
  --install  Run all stages on a fresh Arch VM from a local TTY.
             Development only: take a VM snapshot before use.
HELP
}

main() {
    if (( $# > 1 )); then die 'Expected at most one argument.'; fi
    case "${1:---check}" in
        --help|-h) usage ;;
        --version) cat "$ROOT/VERSION" ;;
        --plan) validate_manifests "$ROOT/packages"; show_plan "$ROOT/packages"; phase2_plan; phase3_plan; hardware_plan; security_plan; printf "\nPhase 6: combined installation, inventory and recovery record.\n" ;;
        --check)
            (( EUID != 0 )) || die 'Run as your normal user, not root or sudo.'
            init_log
            log 'Phase 6: checking local prerequisites only.'
            validate_manifests "$ROOT/packages"
            preflight
            log 'PASS: Phase 6 checks complete. No packages, configuration, or services changed.'
            log "Log: $LOG_FILE"
            ;;
        --install-desktop)
            (( EUID != 0 )) || die 'Run as your normal user, not root or sudo.'
            init_log
            validate_manifests "$ROOT/packages"
            preflight
            log "Log: $LOG_FILE"
            security_package_policy
            phase2_install
            ;;
        --install-apps)
            (( EUID != 0 )) || die 'Run as your normal user, not root or sudo.'
            init_log
            validate_manifests "$ROOT/packages"
            preflight
            log "Log: $LOG_FILE"
            security_package_policy
            phase3_install
            ;;
        --install-integration)
            (( EUID != 0 )) || die 'Run as your normal user, not root or sudo.'
            init_log
            validate_manifests "$ROOT/packages"
            preflight
            log "Log: $LOG_FILE"
            security_package_policy
            phase4_install
            ;;
        --install-security)
            (( EUID != 0 )) || die 'Run as your normal user, not root or sudo.'
            init_log
            validate_manifests "$ROOT/packages"
            preflight
            log "Log: $LOG_FILE"
            phase5_install
            ;;
        --update)
            (( EUID != 0 )) || die 'Run as your normal user, not root or sudo.'
            init_log
            validate_manifests "$ROOT/packages"
            preflight
            workflow_update
            ;;
        --install)
            (( EUID != 0 )) || die 'Run as your normal user, not root or sudo.'
            init_log
            validate_manifests "$ROOT/packages"
            preflight
            security_package_policy
            workflow_install
            ;;
        *) die 'Unknown argument. Use --help.' ;;
    esac
}
main "$@"
