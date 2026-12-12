#!/usr/bin/env python3
"""Copy bundled personal wallpapers without replacing local files."""
import os
from pathlib import Path
import shutil
import stat
import tempfile

from desktop_prompt import safe_path
from desktop_preferences import WALLPAPER_DIR, ensure_wallpapers

ROOT = Path(__file__).resolve().parents[1]
EXTENSIONS = {'.png', '.jpg', '.jpeg', '.webp'}


def plan_wallpapers(home, source):
    """Preflight all source and destination paths; do not modify either tree."""
    if source.is_symlink() or not source.is_dir():
        raise ValueError(f'Missing or unsafe wallpaper source: {source}')
    files = []
    for directory, dirs, names in os.walk(source, followlinks=False):
        directory = Path(directory)
        for name in sorted(dirs + names):
            path = directory / name
            info = path.lstat()
            if stat.S_ISDIR(info.st_mode):
                continue
            if not stat.S_ISREG(info.st_mode):
                raise ValueError(f'Unsafe wallpaper source: {path}')
            if path.suffix.lower() not in EXTENSIONS:
                continue
            if info.st_size == 0:
                raise ValueError(f'Empty wallpaper: {path}')
            relative = str(Path(WALLPAPER_DIR) / path.relative_to(source))
            dest = safe_path(home, relative)
            if dest.exists():
                if not dest.is_file():
                    raise ValueError(f'Expected wallpaper file: {dest}')
                continue  # Never overwrite a local image, even at the default path.
            files.append((relative, path))
    default = source / 'nord/astronaut.png'
    if default.is_symlink() or not default.is_file() or default.stat().st_size == 0:
        raise ValueError('Expected nonempty wallpapers/nord/astronaut.png')
    return sorted(files)


def install_wallpapers(home, files):
    ensure_wallpapers(home)
    for relative, source in files:
        dest = safe_path(home, relative)
        dest.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
        fd, tmp = tempfile.mkstemp(prefix='.arch-wallpaper-', dir=dest.parent)
        try:
            with os.fdopen(fd, 'wb') as output, source.open('rb') as input_file:
                shutil.copyfileobj(input_file, output)
                output.flush()
                os.fsync(output.fileno())
            try:
                # Atomic publication without overwriting a concurrently created file.
                os.link(tmp, dest)
                print(f'Installed wallpaper: {dest}')
            except FileExistsError:
                if not safe_path(home, relative).is_file():
                    raise ValueError(f'Unsafe wallpaper destination: {dest}')
        finally:
            Path(tmp).unlink(missing_ok=True)


if __name__ == '__main__':
    if os.getuid() == 0:
        raise SystemExit('Run as your normal user, not sudo.')
    try:
        home = Path.home()
        install_wallpapers(home, plan_wallpapers(home, ROOT / 'wallpapers'))
    except (OSError, ValueError) as exc:
        raise SystemExit(f'Wallpaper installation failed: {exc}') from exc
