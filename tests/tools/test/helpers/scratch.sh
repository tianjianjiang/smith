#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../../tools/test/helpers/scratch.sh"
fail() { echo "FAIL: $1"; exit 1; }

PARENT="$(mktemp -d "${TMPDIR:-/tmp}/smith.XXXXXX")" || fail "setup: no parent folder"
EMPTY="$PARENT/empty"
mkdir "$EMPTY" || fail "setup: no empty folder"

folder=$(TMPDIR="$EMPTY/" scratch_folder) || fail "scratch_folder must succeed under a TMPDIR that ends in a slash"
[ -d "$folder" ] || fail "scratch_folder must make a folder, got: $folder"
[ "$(dirname "$folder")" = "$EMPTY" ] || fail "scratch_folder must make its folder directly in TMPDIR, got: $folder"
case "$folder" in
  *//*) fail "scratch_folder must not print a doubled slash, got: $folder" ;;
esac
case "$(basename "$folder")" in
  smith.??????) ;;
  *) fail "scratch_folder must name its folder smith.XXXXXX, got: $folder" ;;
esac
[ -z "$(ls -A "$folder")" ] || fail "scratch_folder must make an empty folder"

file=$(TMPDIR="$EMPTY" scratch_file) || fail "scratch_file must succeed"
[ -f "$file" ] && [ ! -s "$file" ] || fail "scratch_file must make an empty file, got: $file"
[ "$(dirname "$file")" = "$EMPTY" ] || fail "scratch_file must make its file directly in TMPDIR, got: $file"
case "$(basename "$file")" in
  smith.??????) ;;
  *) fail "scratch_file must name its file smith.XXXXXX, got: $file" ;;
esac

[ "$(ls -A "$EMPTY" | wc -l | tr -d ' ')" = 2 ] || fail "the two calls must make exactly two entries in TMPDIR, found: $(ls -A "$EMPTY")"

TMPDIR="$PARENT/no-such-folder" scratch_folder 2>/dev/null && fail "scratch_folder must fail when TMPDIR names no folder"
TMPDIR="$PARENT/no-such-folder" scratch_file 2>/dev/null && fail "scratch_file must fail when TMPDIR names no folder"

echo "PASS: scratch"
