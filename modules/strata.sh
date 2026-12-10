#!/usr/bin/env bash
strata_prepare() {
    local work=$1 name base=https://github.com/lgse/strata/releases/latest/download
    mkdir -p "$work"
    curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' --max-filesize 32768 --max-time 120 "$base/strata-update-manifest.json" -o "$work/manifest.json"
    curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' --max-filesize 8192 --max-time 120 "$base/strata-update-manifest.signatures.json" -o "$work/signatures.json"
    name=$(python3 "$ROOT/modules/strata_verify.py" name "$work")
    curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' --max-filesize 134217728 --max-time 600 "$base/$name" -o "$work/$name"
    python3 "$ROOT/modules/strata_verify.py" extract "$work"
    log "Verified signed Strata archive: $name"
}
strata_install() {
    local files=$1 bin=$HOME/.local/bin/strata share=$HOME/.local/share id=io.github.lgse.Strata
    local desktop=$files/$id.desktop service=$files/$id.FileManager1.service
    # Restrict HOME to ordinary paths before embedding an absolute path in desktop/D-Bus files.
    [[ $HOME =~ ^/[a-zA-Z0-9_./-]+$ ]] || die 'Unsupported HOME path for desktop integration.'
    grep -Eq '^Exec=strata( |$)' "$desktop" || die 'Unexpected Strata desktop entry.'
    grep -Eq '^Exec=/usr/bin/strata( |$)' "$service" || die 'Unexpected Strata service entry.'
    sed -Ei "s@^Exec=strata( |$)@Exec=$bin\1@" "$desktop"
    sed -Ei "s@^Exec=/usr/bin/strata( |$)@Exec=$bin\1@" "$service"
    install_new "$files/strata" "$bin" 755
    install_new "$desktop" "$share/applications/$id.desktop" 644
    install_new "$files/$id.svg" "$share/icons/hicolor/scalable/apps/$id.svg" 644
    install_new "$service" "$share/dbus-1/services/$id.FileManager1.service" 644
    update-desktop-database "$share/applications"
    # Do not execute third-party binaries while the installer holds sudo authorization.
}
