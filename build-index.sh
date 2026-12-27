#!/bin/sh
set -eu
cd "$(dirname "$0")"
export LC_ALL=C
mkdir -p debs
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
if [ -n "$(find debs -type f -name '*.deb' -print -quit)" ]; then
  dpkg-scanpackages --multiversion debs /dev/null > "$tmp/Packages"
else
  : > "$tmp/Packages"
fi
gzip -n -c "$tmp/Packages" > "$tmp/Packages.gz"
bzip2 -c "$tmp/Packages" > "$tmp/Packages.bz2"
{
  printf '%s\n' 'Origin: Alice898' 'Label: Alice898 Tweaks' 'Suite: stable' 'Version: 1.0' 'Codename: stable' 'Architectures: iphoneos-arm64e iphoneos-arm64 iphoneos-arm' 'Components: main' 'Description: Alice898 Sileo Repository'
  printf 'Date: %s\n' "$(date -u '+%a, %d %b %Y %H:%M:%S UTC')"
  for pair in 'MD5Sum md5sum' 'SHA256 sha256sum'; do
    set -- $pair
    printf '%s:\n' "$1"
    for f in Packages Packages.gz Packages.bz2; do
      hash=$($2 "$tmp/$f"); hash=${hash%% *}
      printf ' %s %s %s\n' "$hash" "$(wc -c < "$tmp/$f" | tr -d ' ')" "$f"
    done
  done
} > "$tmp/Release"
for f in Packages Packages.gz Packages.bz2 Release; do mv "$tmp/$f" "$f"; done
