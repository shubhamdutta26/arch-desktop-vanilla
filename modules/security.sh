#!/usr/bin/env bash
# Validate effective pacman configuration, including per-repository overrides.
security_signature_ok() {
    local levels=" $1 "
    levels=${levels//$'\n'/ }
    [[ $levels == *' PackageRequired '* && $levels == *' PackageTrustedOnly '* &&
       $levels != *' PackageOptional '* && $levels != *' PackageNever '* &&
       $levels != *' PackageTrustAll '* ]]
}
security_package_policy() {
    local global repos repo levels
    global=$(pacman-conf SigLevel) || die 'Cannot read pacman signature policy.'
    security_signature_ok "$global" || die 'Require trusted signatures for repository packages.'
    repos=$(pacman-conf --repo-list) || die 'Cannot enumerate pacman repositories.'
    [[ -n $repos ]] || die 'No pacman repositories enabled.'
    while IFS= read -r repo; do
        case "$repo" in core|extra|multilib) ;; *) die "Unreviewed enabled package repository: $repo" ;; esac
        levels=$(pacman-conf --repo "$repo" SigLevel) || die "Cannot read signature policy: $repo"
        security_signature_ok "${levels:-$global}" || die "Weak package signature policy: $repo"
    done <<< "$repos"
}
security_plan() {
    printf '\nPhase 5: trusted official repository signatures; nftables IPv4/IPv6 host firewall; conservative sysctl hardening; service audit.\n'
    printf '  Firewall: deny unsolicited inbound and forwarding; allow outbound, DHCP, ICMP and established traffic.\n'
    printf '  No sudoers, bootloader, disk encryption or Secure Boot changes.\n'
}
security_guard_config() {
    local file=$1 expected=$2
    if [[ -e $file || -L $file ]]; then
        [[ -f $file && ! -L $file ]] || die "Unsafe security configuration path: $file"
        cmp -s "$file" "$expected" || die "Existing unmanaged security configuration: $file"
    fi
}
security_guard_firewall() {
    local unit
    for unit in nftables.service firewalld.service ufw.service iptables.service ip6tables.service docker.service docker.socket libvirtd.service libvirtd.socket; do
        if phase4_service_conflict "$unit"; then
            # Allow the installer-managed, enabled but inactive nftables unit on a pre-reboot retry.
            if [[ $unit == nftables.service ]] && ! systemctl is-active --quiet "$unit" &&
                cmp -s /etc/nftables.conf "$ROOT/config/security/nftables.conf"; then continue; fi
            die "Existing firewall or networking service: $unit; use a clean VM."
        fi
    done
}
security_guard_nft_file() {
    local file=/etc/nftables.conf
    if [[ -e $file || -L $file ]]; then
        [[ -f $file && ! -L $file ]] || die 'Unsafe nftables configuration path.'
        if ! cmp -s "$file" "$ROOT/config/security/nftables.conf"; then
            # Only replace a verified, unmodified package-owned default.
            local info
            info=$(LC_ALL=C pacman -Qii nftables) || die 'Cannot verify nftables package default.'
            grep -Eq '^[[:space:]]*(Backup Files[[:space:]]*:[[:space:]]*)?[[:space:]]*(UNMODIFIED[[:space:]]+/etc/nftables\.conf|/etc/nftables\.conf[[:space:]]+\[unmodified\])[[:space:]]*$' <<< "$info" || die 'Existing modified nftables config; refusing to overwrite.'
        fi
    fi
}
phase5_install() (
    local keeper='' backup rules units
    [[ -t 0 && -z ${WAYLAND_DISPLAY:-} && -z ${DISPLAY:-} && -z ${SSH_CONNECTION:-} && ${XDG_SESSION_TYPE:-tty} == tty ]] || die 'Run on a fresh Arch VM from a local TTY, before reboot.'
    security_package_policy
    security_guard_firewall
    security_guard_nft_file
    security_guard_config /etc/sysctl.d/90-arch-desktop.conf "$ROOT/config/security/90-arch-desktop.conf"
    [[ -d /etc/sysctl.d && ! -L /etc/sysctl.d ]] || die 'Unsafe sysctl directory.'
    systemctl is-enabled --quiet greetd.service || die 'Install desktop foundation first.'
    systemctl is-enabled --quiet NetworkManager.service || die 'Install system integration first.'
    sudo -v
    (while sleep 30; do sudo -n -v || exit; done) &
    keeper=$!
    trap 'kill "$keeper" 2>/dev/null || true; wait "$keeper" 2>/dev/null || true' EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    # Check live nft rules before and after package installation; never flush them.
    if command -v nft >/dev/null 2>&1; then
        rules=$(sudo -n nft list ruleset) || die 'Cannot inspect firewall.'
        [[ -z $rules ]] || die 'Existing live nftables rules; refusing to modify.'
    fi
    sudo -n pacman -Syu --needed --noconfirm -- nftables 2>&1 | tee -a "$LOG_FILE"
    security_guard_firewall
    security_guard_nft_file
    security_guard_config /etc/sysctl.d/90-arch-desktop.conf "$ROOT/config/security/90-arch-desktop.conf"
    rules=$(sudo -n nft list ruleset) || die 'Cannot inspect firewall.'
    [[ -z $rules ]] || die 'Existing live nftables rules; refusing to modify.'
    sudo -n nft -c -f "$ROOT/config/security/nftables.conf" || die 'Firewall validation failed; no configuration installed.'
    if ! cmp -s /etc/nftables.conf "$ROOT/config/security/nftables.conf"; then
        backup=$(create_system_backup firewall) || die 'Cannot create firewall backup.'
        if [[ -f /etc/nftables.conf ]]; then sudo -n cp -a -- /etc/nftables.conf "$backup/nftables.conf"; fi
        log "Firewall backup: $backup"
        sudo -n install -o root -g root -m 644 -- "$ROOT/config/security/nftables.conf" /etc/nftables.conf
    fi
    sudo -n install -o root -g root -m 644 -- "$ROOT/config/security/90-arch-desktop.conf" /etc/sysctl.d/90-arch-desktop.conf
    sudo -n systemctl enable nftables.service
    systemctl is-enabled --quiet nftables.service || die 'Firewall not enabled.'
    units=$(systemctl list-unit-files --type=service --state=enabled --no-legend --plain) || die 'Cannot audit enabled system services.'
    log 'Enabled system services (review; no unrelated services changed):'
    log "$units"
    log 'Phase 5 configured for next boot. No live firewall or sysctl settings changed. Verify after reboot.'
)
