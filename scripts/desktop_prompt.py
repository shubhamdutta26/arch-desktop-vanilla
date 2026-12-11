#!/usr/bin/env python3
"""Initialize Starship in Bash without replacing existing shell configuration."""
import os
from pathlib import Path
import re
import stat
import subprocess
import tempfile

BEGIN = b'# >>> arch-desktop starship >>>'
END = b'# <<< arch-desktop starship <<<'
BLOCK = BEGIN + b'\nif [[ $- == *i* ]] && command -v starship >/dev/null 2>&1; then\n    eval "$(starship init bash)"\nfi\n' + END + b'\n'


def safe_path(home, relative):
    path = home
    parts = Path(relative).parts
    if not parts or Path(relative).is_absolute() or '..' in parts:
        raise ValueError('Unsafe relative path')
    for i, part in enumerate(parts):
        path = path / part
        if path.is_symlink():
            raise ValueError(f'Symlinked destination: {path}')
        if path.exists():
            info = path.stat()
            if info.st_uid != os.getuid():
                raise ValueError(f'Not owned by current user: {path}')
            if i < len(parts) - 1 and not stat.S_ISDIR(info.st_mode):
                raise ValueError(f'Expected directory: {path}')
    return path


def read_file(path):
    if not path.exists():
        return None
    if not path.is_file() or path.is_symlink():
        raise ValueError(f'Expected regular file: {path}')
    return path.read_bytes(), stat.S_IMODE(path.stat().st_mode)


def atomic_file(path, entry):
    if entry is None:
        path.unlink(missing_ok=True)
        return
    content, mode = entry
    path.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    fd, name = tempfile.mkstemp(prefix='.arch-desktop-', dir=path.parent)
    try:
        with os.fdopen(fd, 'wb') as f:
            f.write(content)
            f.flush()
            os.fsync(f.fileno())
            os.fchmod(f.fileno(), mode)
        os.replace(name, path)
    finally:
        Path(name).unlink(missing_ok=True)


def prompt_entry(existing):
    old, mode = existing or (b'', 0o600)
    if BEGIN in old or END in old:
        if old.count(BEGIN) != 1 or old.count(END) != 1 or BLOCK not in old:
            raise ValueError('Modified Starship managed block; review ~/.bashrc manually.')
        return existing
    if re.search(rb'(?m)^[ \t]*[^#\n]*\bstarship[ \t]+init[ \t]+bash\b', old):
        return existing  # Respect an existing manual initialization.
    return (old + (b'\n' if old and not old.endswith(b'\n') else b'') + b'\n' + BLOCK, mode)


def verify_bash(entry):
    if entry is not None:
        subprocess.run(['bash', '-n'], input=entry[0], check=True)


def main():
    # Used only at the end of the fresh base installation.
    if os.getuid() == 0:
        raise SystemExit('Run as your normal user.')
    home = Path.home()
    path = safe_path(home, '.bashrc')
    old = read_file(path)
    new = prompt_entry(old)
    verify_bash(new)
    if old != new:
        state = safe_path(home, '.local/state/arch-desktop')
        state.mkdir(parents=True, exist_ok=True, mode=0o700)
        backup = Path(tempfile.mkdtemp(prefix='prompt-', dir=state))
        if old is not None:
            atomic_file(backup / 'bashrc', (old[0], 0o600))
        else:
            (backup / 'bashrc-was-absent').touch(mode=0o600)
        atomic_file(path, new)
        print(f'Starship Bash prompt enabled. Previous shell configuration: {backup}')


if __name__ == '__main__':
    main()
