#!/bin/sh
# get-rg-tools.sh: installs Reservoir Gods' rg-asm, rg-dis and rg-pack (Linux x64) in .tools/rg/
# Binaries by Reservoir Gods, MIT or Apache-2.0, https://rg.atari.org/tools/tos-dev/
# Versions and checksums are pinned to those tested in docs/23. Needs curl, unzip, sha256sum.
set -e
cd "$(dirname "$0")/.."
BASE=https://storage.googleapis.com/rg-tools-public/tools
DEST=.tools/rg
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$DEST"

get() {	# name version sha256
	if "$DEST/$1" --version 2>/dev/null | grep -q "$2"; then echo "$1 $2: already installed"; return; fi
	curl -sSf -m 300 -o "$TMP/$1.zip" "$BASE/$1/$2/$1-$2-linux-x64.zip"
	echo "$3  $TMP/$1.zip" | sha256sum -c - >/dev/null || { echo "$1: checksum mismatch" >&2; exit 1; }
	unzip -q -o "$TMP/$1.zip" -d "$TMP/$1"
	cp "$TMP/$1/$1" "$DEST/$1" && chmod +x "$DEST/$1"
	cp "$TMP/$1/README.md" "$DEST/$1.README.md"
	cp "$TMP/$1/LICENSE-MIT" "$DEST/LICENSE-MIT"
	echo "$1 $2: installed in $DEST"
}
get rg-asm  0.14.41 783230151afa73b2fe0eabddf9df32be8f84b646e9fa8a40c0d3500b771575ad
get rg-dis  0.26.18 c3887cc6df4ec1c698ecd25ed67613a2f2b6487f5eea1e0540625fd10f847f98
get rg-pack 0.7.4   c13c5e57eba49cb303eb00c1e36638b602714477741f06d63029513a413b3350
