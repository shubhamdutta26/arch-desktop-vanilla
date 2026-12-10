#!/usr/bin/env bash
# Refuse competing managers instead of breaking the live network or replacing user services.
phase4_service_conflict() {
    local unit=$1 state
    shift
    if systemctl "$@" is-active --quiet "$unit"; then return 0; fi
    state=$(systemctl "$@" is-enabled "$unit" 2>/dev/null) || true
    [[ $state == enabled || $state == enabled-runtime || $state == linked || $state == linked-runtime ]]
}
phase4_guard_services() {
    local unit
    for unit in systemd-networkd.service systemd-networkd.socket dhcpcd.service iwd.service connman.service tuned.service tlp.service; do
        if phase4_service_conflict "$unit"; then
            die "Conflicting service: $unit. Use the documented clean NetworkManager baseline."
        fi
    done
    for unit in /etc/systemd/system/dhcpcd@*.service /etc/systemd/system/wpa_supplicant@*.service; do
        [[ -e $unit || -L $unit ]] || continue
        die "Standalone networking unit found: $unit"
    done
    # Check instantiated services, including those enabled via target wants directories.
    local units
    units=$(systemctl list-units --type=service --state=active --no-legend --plain) || die 'Cannot inspect active services.'
    if grep -Eq '^[[:space:]]*(dhcpcd|wpa_supplicant)@[^[:space:]]+\.service' <<< "$units"; then die 'Standalone per-interface network service active.'; fi
    units=$(systemctl list-unit-files --type=service --state=enabled,enabled-runtime --no-legend --plain) || die 'Cannot inspect enabled services.'
    if grep -Eq '^[[:space:]]*(dhcpcd|wpa_supplicant)@[^[:space:]]+\.service' <<< "$units"; then die 'Standalone per-interface network service enabled.'; fi
    for unit in pulseaudio.service pulseaudio.socket pipewire-media-session.service; do
        if phase4_service_conflict "$unit" --user; then
            die "Conflicting user audio unit: $unit"
        fi
    done
}
phase4_enable_services() {
    sudo -n systemctl enable NetworkManager.service bluetooth.service
    systemctl --user enable pipewire.socket pipewire-pulse.socket wireplumber.service xdg-user-dirs.service
    local unit
    for unit in NetworkManager.service bluetooth.service; do
        systemctl is-enabled --quiet "$unit" || die "System unit not enabled: $unit"
    done
    for unit in pipewire.socket pipewire-pulse.socket wireplumber.service xdg-user-dirs.service; do
        systemctl --user is-enabled --quiet "$unit" || die "User unit not enabled: $unit"
    done
    # D-Bus activation is the upstream default for portals, UDisks and power profiles.
    # Never start or restart networking or graphical services during installation.
}
