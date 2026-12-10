#!/usr/bin/env bash
set -Eeuo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
stage=$(bash "$ROOT/scripts/stage-desktop-profile.sh")
trap 'rm -rf -- "$stage"' EXIT
for module in integration applications services; do
    cmp "$ROOT/config/hypr/$module.lua" "$stage/hypr/arch-desktop/$module.lua"
done
cmp "$ROOT/config/noctalia/arch-desktop.toml" "$stage/noctalia/arch-desktop.toml"
[[ ! -e $stage/hypr/noctalia.lua && ! -e $stage/hypr/local.lua ]]
python3 - "$stage" <<'PY'
import pathlib
import sys
import tomllib
p = pathlib.Path(sys.argv[1])
c = tomllib.loads((p / 'noctalia/config.toml').read_text())
assert 'position' in c['bar']['default']
assert c['theme']['source'] == 'builtin'
assert c['lockscreen']['enabled'] and c['lockscreen']['lock_before_suspend']
assert c['idle']['behavior']['lock']['enabled']
assert c['shell']['polkit_agent']
assert c['lockscreen_widgets']['widget_order'] == []
assert 'widget' not in c['lockscreen_widgets']
assert not c['lockscreen_widgets']['enabled']
assert 'eDP-1' not in (p / 'noctalia/config.toml').read_text()
assert 'epic-mouse-v1' not in (p / 'hypr/personal/input.lua').read_text()
PY
if command -v luac >/dev/null 2>&1; then
    while IFS= read -r -d '' file; do
        luac -p "$file"
    done < <(find "$stage/hypr" -type f -name '*.lua' -print0)
else
    printf 'SKIP: luac not installed\n'
fi
printf 'PASS: desktop profile staging and portable configuration\n'
