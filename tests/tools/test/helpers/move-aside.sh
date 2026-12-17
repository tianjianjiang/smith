#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../../tools/test/helpers/scratch.sh"
LIB="$HERE/../../../../tools/test/helpers/move-aside.mjs"
TMPD="$(scratch_folder)" || { echo "FAIL: setup: mktemp"; exit 2; }
[ -f "$LIB" ] || { echo "FAIL: the helper under test does not exist: $LIB"; exit 1; }

failures=0
fail() { echo "FAIL: $1"; failures=$((failures + 1)); }
move_aside() { TMPDIR="$TMPD/aside" node --input-type=module -e 'const { moveAside } = await import(process.argv[1]); console.log(moveAside(process.argv[2]) ?? "ABSENT");' "$LIB" "$1"; }

mkdir "$TMPD/aside" "$TMPD/plain"
printf 'kept\n' > "$TMPD/plain/flag"
moved=$(move_aside "$TMPD/plain/flag") || fail "a plain file: moveAside must succeed, got: $moved"
[ ! -e "$TMPD/plain/flag" ] || fail "a plain file: it must be gone from its place"
[ "$(cat "$moved" 2>/dev/null)" = kept ] || fail "a plain file: it must sit, unchanged, at the path moveAside returns, got: $moved"
case "$moved" in
  "$TMPD/aside/"*) ;;
  *) fail "a plain file: it must move into a fresh folder under the temporary folder, got: $moved" ;;
esac

mkdir -p "$TMPD/plain/tree/inner"
printf 'leaf\n' > "$TMPD/plain/tree/inner/leaf"
moved=$(move_aside "$TMPD/plain/tree") || fail "a folder: moveAside must succeed, got: $moved"
[ ! -e "$TMPD/plain/tree" ] || fail "a folder: it must be gone from its place"
[ "$(cat "$moved/inner/leaf" 2>/dev/null)" = leaf ] || fail "a folder: its content must move with it, got: $moved"

ln -s "$TMPD/plain/nowhere" "$TMPD/plain/dangling"
moved=$(move_aside "$TMPD/plain/dangling") || fail "a dangling link: moveAside must succeed, got: $moved"
[ ! -L "$TMPD/plain/dangling" ] || fail "a dangling link: it must be gone from its place"
[ "$(readlink "$moved" 2>/dev/null)" = "$TMPD/plain/nowhere" ] || fail "a dangling link: it must move as a link, its target kept, got: $moved"

mkdir "$TMPD/plain/first" "$TMPD/plain/second"
printf 'one\n' > "$TMPD/plain/first/same"
printf 'two\n' > "$TMPD/plain/second/same"
first=$(move_aside "$TMPD/plain/first/same") || fail "two files with one name: the first move must succeed, got: $first"
second=$(move_aside "$TMPD/plain/second/same") || fail "two files with one name: the second move must succeed, got: $second"
[ "$(cat "$first" 2>/dev/null)" = one ] && [ "$(cat "$second" 2>/dev/null)" = two ] || fail "two files with one name: each must keep its own content, got: $first and $second"

out=$(move_aside "$TMPD/plain/absent") || fail "an absent path: moveAside must succeed, got: $out"
[ "$out" = ABSENT ] || fail "an absent path: moveAside must return undefined, got: $out"

printf 'x\n' > "$TMPD/plain/not-a-folder"
move_aside "$TMPD/plain/not-a-folder/child" > /dev/null 2>&1 && fail "a path under a file: moveAside must throw, not report it absent"

move_aside_across_devices() { TMPDIR="$TMPD/aside" node --input-type=module -e '
const { moveAside } = await import(process.argv[1]);
import("node:fs").then(({ renameSync }) => {
  const refuse = (from, to) => { if (to.startsWith(process.argv[3])) throw Object.assign(new Error("cross-device"), { code: "EXDEV" }); renameSync(from, to); };
  const refuseAll = () => { throw Object.assign(new Error("cross-device"), { code: "EXDEV" }); };
  try { console.log(moveAside(process.argv[2], process.argv[4] === "all" ? refuseAll : refuse) ?? "ABSENT"); } catch (error) { console.log("THROWN " + error.code); process.exit(1); }
});' "$LIB" "$1" "$TMPD/aside" "$2"; }

mkdir "$TMPD/other"
printf 'across\n' > "$TMPD/other/flag"
moved=$(move_aside_across_devices "$TMPD/other/flag" some) || fail "a move across devices: moveAside must succeed, got: $moved"
[ ! -e "$TMPD/other/flag" ] || fail "a move across devices: it must be gone from its place"
[ "$(cat "$moved" 2>/dev/null)" = across ] || fail "a move across devices: it must sit, unchanged, at the path moveAside returns, got: $moved"
case "$moved" in
  "$TMPD/other/"*) ;;
  *) fail "a move across devices: it must land beside the source, on the same device, got: $moved" ;;
esac

printf 'stuck\n' > "$TMPD/other/stuck"
out=$(move_aside_across_devices "$TMPD/other/stuck" all) && fail "a move that no folder of the same device can take: moveAside must throw, got: $out"
[ "$out" = "THROWN EXDEV" ] || fail "a move that no folder of the same device can take: it must throw the cross-device error, got: $out"
[ "$(cat "$TMPD/other/stuck" 2>/dev/null)" = stuck ] || fail "a move that failed: the source must stay where it was"

[ "$failures" = 0 ] || exit 1
echo "move-aside: PASS"
