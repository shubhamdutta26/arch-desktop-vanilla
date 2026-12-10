#!/usr/bin/env python3
"""Verify signed Strata metadata and extract only named regular files."""
import hashlib
import json
import pathlib
import re
import subprocess
import sys
import tarfile

KEY = bytes.fromhex("1589903225a2dd3c1bc87125884801552b07fd0a09855cfdbde3b84601cebf3c")
SUFFIX = "-x86_64-unknown-linux-gnu.tar.gz"
FILES = ("strata", "io.github.lgse.Strata.desktop", "io.github.lgse.Strata.svg",
         "io.github.lgse.Strata.FileManager1.service")
MAX_ARCHIVE = 128 * 1024 * 1024


def objects(value):
    if isinstance(value, dict):
        yield value
        for child in value.values():
            yield from objects(child)
    elif isinstance(value, list):
        for child in value:
            yield from objects(child)


def signed_entry(work, key=KEY):
    manifest = (work / "manifest.json").read_bytes()
    signatures = (work / "signatures.json").read_bytes()
    if len(manifest) > 32768 or len(signatures) > 8192:
        raise ValueError("oversized metadata")
    key_id = hashlib.sha256(key).hexdigest()
    matches = [x for x in objects(json.loads(signatures)) if x.get("key_id") == key_id]
    if len(matches) != 1 or not re.fullmatch(r"[0-9a-f]{128}", matches[0].get("signature", "")):
        raise ValueError("missing or invalid trusted signature")
    (work / "key.der").write_bytes(bytes.fromhex("302a300506032b6570032100") + key)
    (work / "signature").write_bytes(bytes.fromhex(matches[0]["signature"]))
    (work / "message").write_bytes(b"strata-update-manifest-v1\0" + manifest)
    subprocess.run(["openssl", "pkeyutl", "-verify", "-rawin", "-pubin", "-keyform", "DER",
                    "-inkey", str(work / "key.der"), "-sigfile", str(work / "signature"),
                    "-in", str(work / "message")], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
    entries = [x for x in objects(json.loads(manifest)) if isinstance(x.get("name"), str)
               and x["name"].endswith(SUFFIX)]
    if len(entries) != 1:
        raise ValueError("expected exactly one x86_64 archive")
    entry = entries[0]
    if not re.fullmatch(r"strata-[0-9]+\.[0-9]+\.[0-9]+" + re.escape(SUFFIX), entry["name"]):
        raise ValueError("unexpected or non-stable archive name")
    if type(entry.get("size")) is not int or not 0 < entry["size"] <= MAX_ARCHIVE:
        raise ValueError("invalid archive size")
    if not re.fullmatch(r"[0-9a-f]{64}", entry.get("sha256", "")):
        raise ValueError("invalid archive hash")
    return entry


def extract_verified(work, entry):
    archive = work / entry["name"]
    if archive.stat().st_size != entry["size"]:
        raise ValueError("archive size mismatch")
    with archive.open("rb") as f:
        if hashlib.file_digest(f, "sha256").hexdigest() != entry["sha256"]:
            raise ValueError("archive hash mismatch")
    top = entry["name"].removesuffix(".tar.gz")
    output = work / "files"
    output.mkdir()
    with tarfile.open(archive, "r:gz") as tf:
        for name in FILES:
            matches = [m for m in tf.getmembers() if m.name == f"{top}/{name}"]
            if len(matches) != 1 or not matches[0].isreg() or matches[0].size > MAX_ARCHIVE:
                raise ValueError(f"unsafe or missing archive member: {name}")
            with tf.extractfile(matches[0]) as f:
                (output / name).write_bytes(f.read())


if __name__ == "__main__":
    mode, directory = sys.argv[1:]
    work = pathlib.Path(directory)
    entry = signed_entry(work)
    if mode == "name":
        print(entry["name"])
    elif mode == "extract":
        extract_verified(work, entry)
    else:
        raise ValueError("unknown mode")
