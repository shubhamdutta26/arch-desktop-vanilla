#!/usr/bin/env bash
brave_prepare() {
    local work=$1 commit=$2
    checkout_reviewed https://aur.archlinux.org/brave-bin.git master "$commit" "$work"
    log "Using reviewed Brave AUR commit $commit"
}
brave_install() (
    local work=$1
    cd "$work" || exit 1
    # No automatic key import, signature bypass, helper or arbitrary AUR dependencies.
    makepkg --verifysource --noconfirm </dev/null
    makepkg --syncdeps --cleanbuild --noconfirm </dev/null
    local -a artifacts
    mapfile -t artifacts < <(makepkg --packagelist)
    [[ ${#artifacts[@]} == 1 && -f ${artifacts[0]} ]] || die 'Unexpected Brave package output.'
    [[ $(pacman -Qp -- "${artifacts[0]}" | cut -d' ' -f1) == brave-bin ]] || die 'Unexpected package name.'
    sudo -n pacman -U --needed --noconfirm -- "${artifacts[0]}"
    local policy=/etc/brave/policies/managed/arch-desktop.json
    if [[ -e $policy || -L $policy ]]; then
        if [[ ! -f $policy || -L $policy ]] || ! cmp -s "$policy" "$ROOT/config/brave/desktop.json"; then
            die 'Existing Brave policy differs.'
        fi
    else
        sudo -n install -d -m 755 /etc/brave/policies/managed
        sudo -n install -o root -g root -m 644 "$ROOT/config/brave/desktop.json" "$policy"
    fi
    pacman -Q brave-bin
)
