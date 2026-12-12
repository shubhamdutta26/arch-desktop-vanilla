#!/usr/bin/env python3
"""Offline cursor archive tests; never modify the real user's theme."""
import importlib.util
import io
from pathlib import Path
import sys
import tarfile
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location('cursor', ROOT / 'scripts/install-personal-cursor.py')
cursor = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cursor)


class CursorTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.home = Path(tmp.name)
        self.archive = self.home / 'fixture.tar.xz'
        self.dest = self.home / cursor.DEST

    def fixture(self, link='left_ptr', extra=None, magic=b'Xcur'):
        with tarfile.open(self.archive, 'w:xz') as tar:
            for name, data in [('index.theme', b'[Icon Theme]'), ('cursor.theme', b'fixture'), ('cursors/left_ptr', magic)]:
                m = tarfile.TarInfo(f'{cursor.THEME}/{name}')
                m.size = len(data)
                tar.addfile(m, io.BytesIO(data))
            m = tarfile.TarInfo(f'{cursor.THEME}/cursors/default')
            m.type = tarfile.SYMTYPE
            m.linkname = link
            tar.addfile(m)
            if extra:
                tar.addfile(tarfile.TarInfo(extra))
        return patch.object(cursor, 'SHA256', cursor.digest(self.archive))

    def test_install_and_rerun(self):
        with self.fixture():
            cursor.install(self.home, self.archive)
            self.assertEqual((self.dest / 'cursors/default').read_bytes(), b'Xcur')
            self.assertTrue((self.dest / 'cursors/default').is_symlink())
            cursor.install(self.home, self.archive)
            (self.dest / 'index.theme').write_text('custom')
            with self.assertRaisesRegex(ValueError, 'Existing cursor theme differs'):
                cursor.install(self.home, self.archive)
            self.assertEqual((self.dest / 'index.theme').read_text(), 'custom')

    def test_checksum(self):
        self.fixture()
        with self.assertRaisesRegex(ValueError, 'SHA-256 mismatch'):
            cursor.install(self.home, self.archive)
        self.assertFalse(self.dest.exists())

    def test_unsafe_link(self):
        with self.fixture(link='../../outside'):
            with self.assertRaisesRegex(ValueError, 'Unsafe cursor symbolic link'):
                cursor.install(self.home, self.archive)
        self.assertFalse(self.dest.exists())

    def test_unsafe_path(self):
        with self.fixture(extra=f'{cursor.THEME}/../../outside'):
            with self.assertRaisesRegex(ValueError, 'Unsafe or duplicate archive path'):
                cursor.install(self.home, self.archive)
        self.assertFalse(self.dest.exists())

    def test_invalid_cursor(self):
        with self.fixture(magic=b'fake'):
            with self.assertRaisesRegex(ValueError, 'Invalid XCursor'):
                cursor.install(self.home, self.archive)
        self.assertFalse(self.dest.exists())

    def test_symlink_destination(self):
        (self.home / '.local').symlink_to(self.home, target_is_directory=True)
        with self.fixture():
            with self.assertRaisesRegex(ValueError, 'Symlinked destination'):
                cursor.install(self.home, self.archive)


if __name__ == '__main__':
    unittest.main()
