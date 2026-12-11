#!/usr/bin/env python3
"""Seed Strata integration defaults once, without modifying existing preferences."""
import os
from pathlib import Path
import tomllib

from desktop_prompt import safe_path, read_file

DEFAULTS = Path(__file__).resolve().parents[1] / 'config/strata/settings.toml'


def setup(home):
    path = safe_path(home, '.config/strata/settings.toml')
    if read_file(path) is not None:
        return False
    content = DEFAULTS.read_bytes()
    tomllib.loads(content.decode())
    path.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    # Exclusive creation: even a concurrent first launch cannot be overwritten.
    try:
        fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW, 0o600)
    except FileExistsError:
        if read_file(safe_path(home, '.config/strata/settings.toml')) is not None:
            return False
        raise
    with os.fdopen(fd, 'wb') as stream:
        stream.write(content)
    return True


if __name__ == '__main__':
    if os.getuid() == 0:
        raise SystemExit('Run as your normal user, not sudo.')
    home = Path.home()
    if os.environ.get('XDG_CONFIG_HOME', str(home / '.config')) != str(home / '.config'):
        raise SystemExit('Standard XDG configuration path required.')
    print('Strata defaults installed.' if setup(home) else 'Existing Strata settings preserved.')
