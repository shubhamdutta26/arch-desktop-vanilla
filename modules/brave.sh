#!/usr/bin/env bash
brave_pin_current() {
    local commit=$1 remote
    remote=$(timeout 90 git ls-remote --exit-code https://aur.archlinux.org/brave-bin.git refs/heads/master) || return 1
    [[ $remote == "$commit"$'\trefs/heads/master' ]]
}
brave_prepare() {
    local work=$1 commit=$2
    checkout_reviewed https://aur.archlinux.org/brave-bin.git master "$commit" "$work"
    log "Using reviewed Brave AUR commit $commit"
}
brave_install() (
    local work=$1 commit id state artifact policy
    commit=$(git -C "$work" rev-parse HEAD)
    [[ $commit =~ ^[0-9a-f]{40}$ ]] || die 'Invalid Brave build revision.'
    brave_pin_current "$commit" || die 'Brave source changed since review; refuse stale or unknown recipe.'
    id="adbrave-$(cut -c1-18 /proc/sys/kernel/random/uuid)"
    state="/var/lib/$id"
    sudo -n test ! -e "$state" || die 'Build state already exists.'
    sudo -n test ! -L "$state" || die 'Unsafe build state.'
    sudo -n useradd --system --user-group --no-create-home --home-dir "$state" --shell /usr/bin/nologin "$id"
    trap 'sudo -n systemctl stop "$id.service" >/dev/null 2>&1 || true; sudo -n rm -rf -- "$state"; sudo -n userdel "$id"' EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    # A separate temporary non-login UID has no access to the invoking user's home or sudo timestamp.
    # All build dependencies are preinstalled from official repositories; no makepkg -s.
    # shellcheck disable=SC2016
    sudo -n systemd-run --unit="$id" --wait --pipe --collect --expand-environment=no \
        --property="User=$id" --property="Group=$id" --property="StateDirectory=$id" \
        --property=StateDirectoryMode=0700 --property=ProtectHome=yes \
        --property=ProtectSystem=strict --property=NoNewPrivileges=yes \
        --property=PrivateTmp=yes --property=PrivateDevices=yes \
        --property=ProtectKernelTunables=yes --property=ProtectKernelModules=yes \
        --property=ProtectControlGroups=yes \
        --property=RuntimeMaxSec=1800 \
        /usr/bin/bash -Eeuc '
            export HOME="$STATE_DIRECTORY" PKGDEST="$STATE_DIRECTORY/out"
            export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
            mkdir -p "$PKGDEST"
            cd "$STATE_DIRECTORY"
            git clone --no-checkout --single-branch --branch master https://aur.archlinux.org/brave-bin.git recipe
            cd recipe
            git -c core.hooksPath=/dev/null checkout --detach "$1"
            test "$(git rev-parse HEAD)" = "$1"
            makepkg --verifysource --noconfirm
            makepkg --cleanbuild --noconfirm
        ' _ "$commit" </dev/null
    local files
    files=$(sudo -n find "$state/out" -maxdepth 1 -type f -name 'brave-bin-*.pkg.tar.zst' -print) || die 'Cannot locate built Brave package.'
    [[ -n $files && $files != *$'\n'* ]] || die 'Unexpected Brave package output.'
    artifact=$files
    [[ $(sudo -n pacman -Qp -- "$artifact" | cut -d' ' -f1) == brave-bin ]] || die 'Unexpected package name.'
    # The reviewed recipe remains trusted packaging code: installing its output is privileged.
    local candidate installed
    candidate=$(sudo -n pacman -Qp -- "$artifact" | cut -d' ' -f2)
    if installed=$(pacman -Q brave-bin 2>/dev/null); then
        [[ $(vercmp "$candidate" "${installed#* }") != -1 ]] || die 'Refusing Brave downgrade.'
    fi
    sudo -n pacman -U --needed --noconfirm -- "$artifact"
    policy=/etc/brave/policies/managed/arch-desktop.json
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
