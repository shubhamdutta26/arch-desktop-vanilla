#!/usr/bin/env python3
"""Capture only the 16 color roles from a reviewed Nord greeter Sync export.

Usage: sudo cat /var/lib/noctalia-greeter/sync.toml | python3 scripts/capture-personal-greeter-palette.py
No live config changes; the output is the tracked personal greeter TOML.
"""
import os
from pathlib import Path
import re
import sys
import tempfile
import tomllib

ROOT = Path(__file__).resolve().parents[1]
PROFILE = ROOT / 'profiles/personal/greeter/greeter.toml'


def capture(template, source):
    current = tomllib.loads(template)['appearance']['palette']
    palette = source['appearance']['palette']
    replacement = {}
    for name in current:
        value = palette[name]
        if not isinstance(value, str) or not re.fullmatch(r'#[0-9a-fA-F]{6}', value):
            raise ValueError(f'Invalid color: {name}')
        replacement[name] = value.lower()
    start = '[appearance.palette]\n'
    prefix, rest = template.split(start, 1)
    _, suffix = rest.split('\n[appearance.wallpaper]', 1)
    result = prefix + start + ''.join(f'{k} = "{v}"\n' for k, v in replacement.items())
    result += '\n[appearance.wallpaper]' + suffix
    tomllib.loads(result)
    return result


def main():
    if os.geteuid() == 0 or sys.stdin.isatty() or len(sys.argv) != 1:
        print('Pipe the Sync TOML as a normal user; never run this script as root.', file=sys.stderr)
        return 1
    try:
        if PROFILE.is_symlink():
            raise ValueError('Symlinked profile refused.')
        result = capture(PROFILE.read_text(), tomllib.loads(sys.stdin.read()))
        fd, name = tempfile.mkstemp(dir=PROFILE.parent, prefix='.palette-')
        try:
            with os.fdopen(fd, 'w') as stream:
                stream.write(result)
                os.fchmod(stream.fileno(), PROFILE.stat().st_mode & 0o777)
            os.replace(name, PROFILE)
        finally:
            Path(name).unlink(missing_ok=True)
        print('Captured greeter palette only. Review git diff before committing.')
        return 0
    except (OSError, ValueError, KeyError, TypeError) as exc:
        print(f'Palette not captured: {exc}', file=sys.stderr)
        return 1


if __name__ == '__main__':
    sys.exit(main())
