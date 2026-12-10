#!/usr/bin/env bash
# Run a locally trusted copy of this script; never pipe an unverified remote script into bash.
set -Eeuo pipefail
umask 077
[[ $# == 3 ]] || { echo 'Usage: bash bootstrap.sh OWNER/REPO TAG TRUSTED-KEYRING.gpg' >&2; exit 2; }
repo=$1 tag=$2 keyring=$3
[[ $repo =~ ^[A-Za-z0-9_-]+/[A-Za-z0-9_.-]+$ && $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+(-dev)?$ ]] || { echo 'Invalid repository or version.' >&2; exit 2; }
[[ $keyring == /* && -f $keyring && ! -L $keyring ]] || { echo 'An independently trusted absolute keyring path is required.' >&2; exit 2; }
(( EUID != 0 )) || { echo 'Run as normal user.' >&2; exit 1; }
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
base="https://github.com/$repo/releases/download/$tag"
name="arch-desktop-$tag.tar.gz"
for file in "$name" "$name.sig"; do
    curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' --max-time 120 --max-filesize 16777216 "$base/$file" -o "$work/$file"
done
# The keyring must be provisioned independently and contain only trusted release keys.
gpgv --keyring "$keyring" "$work/$name.sig" "$work/$name"
mkdir "$work/src"
tar --extract --gzip --file "$work/$name" --directory "$work/src" --no-same-owner --no-same-permissions
[[ -f $work/src/arch-desktop/install.sh && ! -L $work/src/arch-desktop/install.sh ]] || { echo 'Invalid release layout.' >&2; exit 1; }
[[ $(cat "$work/src/arch-desktop/VERSION") == "${tag#v}" ]] || { echo 'Signed release version mismatch.' >&2; exit 1; }
bash "$work/src/arch-desktop/install.sh" --install
