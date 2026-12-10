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

usage() {
    cat <<'HELP'
Arch Desktop — Phase 1 (0.1.0-dev)
Usage: bash install.sh [--check | --plan | --help | --version]
  --check    Validate manifests and local Arch prerequisites (default).
             Writes only a private user-state log; no sudo or network calls.
  --plan     Display planned components and validate manifests; no log.
  --help     Show this help.
  --version  Show development version.
Full installation is intentionally unavailable until later phases.
HELP
}

main() {
    if (( $# > 1 )); then die 'Expected at most one argument.'; fi
    case "${1:---check}" in
        --help|-h) usage ;;
        --version) cat "$ROOT/VERSION" ;;
        --plan) validate_manifests "$ROOT/packages"; show_plan "$ROOT/packages" ;;
        --check)
            (( EUID != 0 )) || die 'Run as your normal user, not root or sudo.'
            init_log
            log 'Phase 1: checking local prerequisites only.'
            validate_manifests "$ROOT/packages"
            preflight
            log 'PASS: Phase 1 checks complete. No packages, configuration, or services changed.'
            log "Log: $LOG_FILE"
            ;;
        --install) die 'Full installation is not implemented in Phase 1.' ;;
        *) die 'Unknown argument. Use --help.' ;;
    esac
}
main "$@"
