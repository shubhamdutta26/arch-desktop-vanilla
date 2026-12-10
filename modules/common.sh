#!/usr/bin/env bash
# Shared output and private logging; no privilege elevation.
LOG_FILE=''
log() {
    local message="$*"
    printf '%s\n' "$message"
    if [[ -n $LOG_FILE ]]; then
        printf '%s %s\n' "$(date -u +'%Y-%m-%dT%H:%M:%SZ')" "$message" >> "$LOG_FILE"
    fi
}
die() {
    log "ERROR: $*" >&2
    exit 1
}
init_log() {
    local state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/arch-desktop"
    [[ $state_dir == /* ]] || die 'XDG_STATE_HOME must be an absolute path.'
    mkdir -p -- "$state_dir"
    [[ -d $state_dir && ! -L $state_dir && -O $state_dir ]] || die 'Unsafe log directory.'
    chmod 700 -- "$state_dir"
    LOG_FILE=$(mktemp -- "$state_dir/check.XXXXXXXX.log")
    chmod 600 -- "$LOG_FILE"
}
