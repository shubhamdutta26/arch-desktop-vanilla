#!/usr/bin/env bash
# Transform the installed upstream example, failing closed if its expected lines change.
render_hyprland() {
    local template=$1 integration=$2 output=$3
    awk '
        /^[[:space:]]*local terminal[[:space:]]*=[[:space:]]*"kitty"[[:space:]]*$/ { print "local terminal = \"alacritty\""; t++; next }
        /^[[:space:]]*local fileManager[[:space:]]*=[[:space:]]*"dolphin"[[:space:]]*$/ { f++; next }
        /^[[:space:]]*local menu[[:space:]]*=[[:space:]]*"hyprlauncher"[[:space:]]*$/ { print "local menu = \"noctalia msg panel-toggle launcher\""; m++; next }
        /^hl.bind\(mainMod \.\. " \+ M",/ { print "hl.bind(mainMod .. \" + M\", hl.dsp.exec_cmd(\"noctalia msg panel-toggle session\"))"; s++; next }
        /^hl.bind\(mainMod \.\. " \+ E", hl.dsp.exec_cmd\(fileManager\)\)/ { print "-- File manager binding is added in Phase 3."; e++; next }
        { print }
        END { if (t != 1 || f != 1 || m != 1 || s != 1 || e != 1) exit 1 }
    ' "$template" > "$output" || return 1
    cat "$integration" >> "$output"
}
