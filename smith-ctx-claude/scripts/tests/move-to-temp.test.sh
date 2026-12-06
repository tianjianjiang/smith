#!/bin/bash
HERE="$(cd "$(dirname "$0")" && pwd)"
LIB="$HERE/../lib-context.sh"
HOOKS=("$HERE/../inject-plan.sh" "$HERE/../enforce-clear.sh" "$HERE/../on-session-clear.sh")
TMPD="$(mktemp -d)"
fail() { printf 'FAIL: %s\n' "$1"; exit 1; }
[ -f "$LIB" ] || fail "the library under test does not exist: $LIB"
for hook in "${HOOKS[@]}"; do [ -f "$hook" ] || fail "a hook that calls the library does not exist: $hook"; done
export CLAUDE_CONFIG_DIR="$TMPD/config"
source "$LIB"

mkdir "$TMPD/fakebin" "$TMPD/brokenbin" "$TMPD/aside"
cat > "$TMPD/fakebin/mktemp" <<EOF
#!/bin/sh
[ "\$#" = 1 ] && [ "\$1" = "-d" ] || { echo "unexpected mktemp arguments: \$*" >&2; exit 2; }
folder="$TMPD/aside/\$(ls "$TMPD/aside" | wc -l | tr -d ' ')"
mkdir "\$folder" && echo "\$folder"
EOF
printf '#!/bin/sh\nexit 1\n' > "$TMPD/brokenbin/mktemp"
chmod +x "$TMPD/fakebin/mktemp" "$TMPD/brokenbin/mktemp"
with_fake_mktemp() { PATH="$TMPD/fakebin:$PATH" "$@"; }
with_broken_mktemp() { PATH="$TMPD/brokenbin:$PATH" "$@"; }
aside_copies() { find "$TMPD/aside" -name "$1" | wc -l | tr -d ' '; }
expired() { touch -h -t 202601010000 "$@"; }

mkdir "$TMPD/plain"
printf 'kept\n' > "$TMPD/plain/flag"
with_fake_mktemp move_file_to_temp "$TMPD/plain/flag" || fail "a plain file: move_file_to_temp must succeed"
[ ! -e "$TMPD/plain/flag" ] || fail "a plain file: it must be gone from its place"
[ "$(cat "$(find "$TMPD/aside" -name flag)")" = kept ] || fail "a plain file: it must sit, unchanged, in a folder mktemp -d made"

out=$(with_fake_mktemp move_file_to_temp "$TMPD/plain/absent" 2>&1) || fail "an absent file: move_file_to_temp must succeed like rm -f, got: $out"
[ -z "$out" ] || fail "an absent file: move_file_to_temp must print nothing, got: $out"

ln -s "$TMPD/nowhere" "$TMPD/plain/dangling"
with_fake_mktemp move_file_to_temp "$TMPD/plain/dangling" || fail "a dangling link: move_file_to_temp must succeed"
[ ! -L "$TMPD/plain/dangling" ] && [ "$(aside_copies dangling)" = 1 ] || fail "a dangling link: the link itself must be moved"

mkdir "$TMPD/stuck"
printf 'still here\n' > "$TMPD/stuck/flag"
out=$(with_broken_mktemp move_file_to_temp "$TMPD/stuck/flag" 2>&1) || fail "mktemp -d fails: move_file_to_temp must still succeed, got: $out"
[ -z "$out" ] || fail "mktemp -d fails: move_file_to_temp must print nothing, got: $out"
[ ! -e "$TMPD/stuck/flag" ] || fail "mktemp -d fails: the file must no longer answer to its name, or a one-shot flag is consumed again"
[ "$(cat "$TMPD/stuck"/.set-aside.flag.*)" = "still here" ] || fail "mktemp -d fails: the file must be kept, unchanged, under a set-aside name beside its old place"

mkdir -p "$TMPD/sweep/inner" "$TMPD/sweep/.model-folder"
printf 'first\n' > "$TMPD/sweep/.model-same"
printf 'second\n' > "$TMPD/sweep/inner/.model-same"
: > "$TMPD/sweep/.model-fresh"
: > "$TMPD/sweep/unrelated"
: > "$TMPD/sweep/.model-folder/inside"
expired "$TMPD/sweep/.model-same" "$TMPD/sweep/inner/.model-same" "$TMPD/sweep/unrelated" "$TMPD/sweep/.model-folder"
with_fake_mktemp move_matching_to_temp "$TMPD/sweep" -name ".model-*" -mmin +1440 || fail "a sweep: move_matching_to_temp must succeed"
[ ! -e "$TMPD/sweep/.model-same" ] && [ ! -e "$TMPD/sweep/inner/.model-same" ] || fail "a sweep: every expired match must be gone from its place"
[ "$(aside_copies .model-same)" = 2 ] || fail "a sweep: two matches with one name must both be kept, got $(aside_copies .model-same)"
[ "$(find "$TMPD/aside" -name .model-same -exec cat {} + | sort | tr '\n' ' ')" = "first second " ] || fail "a sweep: neither same-named match may overwrite the other"
[ -e "$TMPD/sweep/.model-fresh" ] || fail "a sweep: a match younger than the limit must stay"
[ -e "$TMPD/sweep/unrelated" ] || fail "a sweep: an expired file with another name must stay"
[ -e "$TMPD/sweep/.model-folder/inside" ] || fail "a sweep: a matching folder must stay with its content"

out=$(with_fake_mktemp move_matching_to_temp "$TMPD/sweep" -name ".never-*" -mmin +1 2>&1) || fail "a sweep with no match: move_matching_to_temp must succeed, got: $out"
[ -z "$out" ] || fail "a sweep with no match: move_matching_to_temp must print nothing, got: $out"

mkdir "$TMPD/failmv"
printf '#!/bin/sh\nexit 1\n' > "$TMPD/failmv/mv"
chmod +x "$TMPD/failmv/mv"
mkdir "$TMPD/locked"
printf 'must stay\n' > "$TMPD/locked/flag"
SET_ASIDE_COUNT=0
out=$(PATH="$TMPD/failmv:$TMPD/brokenbin:$PATH" move_file_to_temp "$TMPD/locked/flag" 2>&1); status=$?
[ "$status" != 0 ] || fail "both moves fail: move_file_to_temp must return non-zero, or a caller reports a flag consumed that is still there"
[ "$(cat "$TMPD/locked/flag")" = "must stay" ] || fail "both moves fail: the file must stay in place, unchanged"

mkdir "$TMPD/names"
printf 'one\n' > "$TMPD/names/a file with spaces"
printf 'two\n' > "$TMPD/names/$(printf 'a\nb')"
printf 'three\n' > "$TMPD/names/-dash"
with_fake_mktemp move_file_to_temp "$TMPD/names/a file with spaces" || fail "a name with spaces: move_file_to_temp must succeed"
with_fake_mktemp move_file_to_temp "$TMPD/names/$(printf 'a\nb')" || fail "a name with a newline: move_file_to_temp must succeed"
[ -z "$(ls "$TMPD/names" | grep -v '^-dash$')" ] || fail "names with spaces and a newline: both must be gone from their place"
[ "$(find "$TMPD/aside" -type f -name 'a file with spaces' | wc -l | tr -d ' ')" = 1 ] || fail "a name with spaces: the file must sit in a folder mktemp -d made"
[ "$(find "$TMPD/aside" -type f -name 'a*b' -exec cat {} +)" = two ] || fail "a name with a newline: the file must sit, unchanged, in a folder mktemp -d made"
with_broken_mktemp move_file_to_temp "$TMPD/names/-dash" || fail "a name with a dash, set-aside route: move_file_to_temp must succeed"
[ "$(cat "$TMPD/names"/.set-aside.-dash.*)" = three ] || fail "a name with a dash, set-aside route: the file must be kept beside its old place"

mkdir "$TMPD/links"
printf 'target\n' > "$TMPD/links/target"
ln -s "$TMPD/links/target" "$TMPD/links/.model-link"
printf 'line1\n' > "$TMPD/links/.model-$(printf 'x\ny')"
expired "$TMPD/links/.model-link" "$TMPD/links/.model-$(printf 'x\ny')"
with_fake_mktemp move_matching_to_temp "$TMPD/links" -name ".model-*" -mmin +1440 || fail "an expired link and a newline name in a sweep: move_matching_to_temp must succeed"
[ ! -L "$TMPD/links/.model-link" ] && [ "$(aside_copies .model-link)" = 1 ] || fail "an expired link in a sweep: the link itself must be moved"
[ "$(cat "$TMPD/links/target")" = target ] || fail "an expired link in a sweep: what it points to must stay"
[ "$(find "$TMPD/links" -name '.model-*' | wc -l | tr -d ' ')" = 0 ] || fail "a newline name in a sweep: it must be moved"

mkdir "$TMPD/counted"
: > "$TMPD/counted/a"
: > "$TMPD/counted/b"
SET_ASIDE_COUNT=0
with_fake_mktemp move_file_to_temp "$TMPD/counted/a"
[ "$SET_ASIDE_COUNT" = 0 ] || fail "a move to a temp folder: SET_ASIDE_COUNT must stay 0, got $SET_ASIDE_COUNT"
with_broken_mktemp move_file_to_temp "$TMPD/counted/b"
[ "$SET_ASIDE_COUNT" = 1 ] || fail "a move to a set-aside name: SET_ASIDE_COUNT must become 1, got $SET_ASIDE_COUNT"

mkdir "$TMPD/inherited"
cp "$LIB" "$TMPD/inherited/lib-context.sh"
printf '\nmarker_from_inherited_library() { :; }\n' >> "$TMPD/inherited/lib-context.sh"
plan_lib="$HERE/../lib-plan.sh"
out=$(SMITH_CTX_LIB="$TMPD/inherited/lib-context.sh" bash -c 'source "$1" && type -t marker_from_inherited_library && type -t move_file_to_temp' _ "$plan_lib" 2>&1) || fail "an inherited library path: lib-plan.sh must load, got: $out"
[ "$out" = "$(printf 'function\nfunction')" ] || fail "an inherited library path: the functions must come from that file, got: $out"
out=$(SMITH_CTX_LIB="$TMPD/inherited/absent.sh" bash -c 'source "$1"' _ "$plan_lib" 2>&1); status=$?
[ "$status" = 1 ] && case "$out" in *"lib-context.sh not found at $TMPD/inherited/absent.sh"*) true ;; *) false ;; esac || fail "an inherited library path that does not exist: lib-plan.sh must stop with status 1 and name the path, got $status: $out"

ERASING='(^|[^a-zA-Z_])(rm|rmdir|unlink)([^a-zA-Z_]|$)|-delete([^a-zA-Z_-]|$)'
grep -nE -e "$ERASING" "$LIB" && fail "lib-context.sh must not erase anything"
for hook in "${HOOKS[@]}"; do grep -nE -e "$ERASING" "$hook" && fail "$hook must not erase anything"; done

echo "PASS: move-to-temp"
