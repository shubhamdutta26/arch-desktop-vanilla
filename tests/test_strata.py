#!/usr/bin/env python3
import hashlib
import io
import json
import pathlib
import subprocess
import sys
import tarfile
import tempfile
import unittest

sys.dont_write_bytecode = True
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / 'modules'))
from strata_verify import FILES, signed_entry, extract_verified

class Verification(unittest.TestCase):
    def test_signed_archive_and_tampering(self):
        with tempfile.TemporaryDirectory() as directory:
            work = pathlib.Path(directory)
            private = work / 'private.pem'
            subprocess.run(['openssl','genpkey','-algorithm','ED25519','-out',str(private)],check=True)
            public = subprocess.check_output(['openssl','pkey','-in',str(private),'-pubout','-outform','DER'])[-32:]
            name = 'strata-1.2.3-x86_64-unknown-linux-gnu.tar.gz'
            archive = work / name
            def make_archive(unsafe=False):
                with tarfile.open(archive,'w:gz') as tf:
                    for filename in FILES:
                        info = tarfile.TarInfo(name.removesuffix('.tar.gz')+'/'+filename)
                        if unsafe and filename == 'strata':
                            info.type = tarfile.SYMTYPE
                            info.linkname = '/etc/passwd'
                            tf.addfile(info)
                        else:
                            info.size = 3
                            tf.addfile(info,io.BytesIO(b'abc'))
                return {'name':name,'size':archive.stat().st_size,'sha256':hashlib.sha256(archive.read_bytes()).hexdigest()}
            def sign(entry):
                manifest = json.dumps({'assets':[entry]}).encode()
                (work/'manifest.json').write_bytes(manifest)
                (work/'signme').write_bytes(b'strata-update-manifest-v1\0'+manifest)
                signature = subprocess.check_output(['openssl','pkeyutl','-sign','-rawin','-inkey',str(private),'-in',str(work/'signme')])
                (work/'signatures.json').write_text(json.dumps({'signatures':[{'key_id':hashlib.sha256(public).hexdigest(),'signature':signature.hex()}]}))
            entry = make_archive()
            sign(entry)
            self.assertEqual(signed_entry(work,public),entry)
            original = (work/'manifest.json').read_bytes()
            (work/'manifest.json').write_bytes(original+b' ')
            with self.assertRaises(subprocess.CalledProcessError):
                signed_entry(work,public)
            (work/'manifest.json').write_bytes(original)
            original_archive = archive.read_bytes()
            archive.write_bytes(b'x'+original_archive[1:])
            with self.assertRaises(ValueError):
                extract_verified(work,entry)
            archive.write_bytes(original_archive)
            extract_verified(work,entry)
            self.assertEqual((work/'files'/'strata').read_bytes(),b'abc')
            import shutil
            shutil.rmtree(work/'files')
            unsafe = make_archive(True)
            sign(unsafe)
            with self.assertRaises(ValueError):
                extract_verified(work,signed_entry(work,public))

if __name__ == '__main__':
    unittest.main()
