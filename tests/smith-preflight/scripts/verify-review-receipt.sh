#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
ROOT="$(cd "$HERE/../../.." && pwd)"
PREFLIGHT="$ROOT/smith-preflight/SKILL.md"
PROBE_MARK='smith-preflight/scripts/verify-review-receipt.sh'
RECEIPT='smith-review/scripts/review-receipt.mjs'
FULL_RECEIPT='coderabbit ran · /code-review ran · pr-review-toolkit:review-pr ran:code-reviewer,comment-analyzer · security-review NA:docs · code-simplifier NA:docs'

fail() { echo "FAIL: verify-review-receipt: $1"; exit 1; }

[ -r "$PREFLIGHT" ] || fail "cannot read smith-preflight/SKILL.md"
case "$(grep -F -- "$PROBE_MARK" "$PREFLIGHT" | grep -c -F -- '!`')" in
  0) fail "smith-preflight/SKILL.md no longer runs $PROBE_MARK" ;;
  1) ;;
  *) fail "smith-preflight/SKILL.md runs $PROBE_MARK on more than one line" ;;
esac
probe="$(grep -F -- "$PROBE_MARK" "$PREFLIGHT" | grep -F -- '!`' | sed -n 's/^.*!`\(.*\)`$/\1/p')"
[ -n "$probe" ] \
  || fail "the $PROBE_MARK line is not a !\`command\` live-state probe"

GRANT="Bash(sh *$PROBE_MARK*)"
grep -m 1 '^allowed-tools:' "$PREFLIGHT" | grep -q -F -- "$GRANT" \
  || fail "the allowed-tools line of smith-preflight/SKILL.md does not grant $GRANT, so the probe cannot run in the normal permission mode"

TMPD="$(scratch_folder)" && [ -d "$TMPD" ] || fail "mktemp could not create a fixture folder"
for probed_skill in smith-preflight smith-review smith-review-claude; do
  mkdir -p "$TMPD/config/skills" "$TMPD/empty-home" "$TMPD/home/.claude/skills"
  cp -R "$ROOT/$probed_skill" "$TMPD/config/skills/" \
    || fail "could not copy $probed_skill into the CLAUDE_CONFIG_DIR fixture"
  cp -R "$ROOT/$probed_skill" "$TMPD/home/.claude/skills/" \
    || fail "could not copy $probed_skill into the HOME fixture"
done
REPO="$TMPD/repo"
git init -q --bare -b main "$TMPD/remote.git" || fail "could not create the bare remote"
git init -q -b main "$REPO" || fail "could not create the fixture repository"
git -C "$REPO" remote add origin "$TMPD/remote.git" || fail "could not add the origin remote"
repo_git() { git -C "$REPO" -c user.name=t -c user.email=t@example.com -c commit.gpgsign=false "$@"; }
commit_file() {
  printf '%b' "$2" > "$REPO/$1"
  repo_git add "$1" || fail "could not stage $1"
  repo_git commit -q -m "$3" || fail "could not commit $1"
}
commit_file base.txt 'base\n' base
repo_git push -q -u origin main || fail "could not push main"
repo_git remote set-head origin main || fail "could not set the remote head"
git -C "$REPO" switch -q -c feature || fail "could not switch to feature"
commit_file feature.txt 'change\n' feature

check_probe_output() {
  [ "$status" = 0 ] \
    || fail "with $2 and $3, the probe in smith-preflight/SKILL.md exited $status, got: $out"
  printf '%s\n' "$out" | grep -q -E "^review-converged $1([: ]|\$)" \
    || fail "with $2 and $3, the probe in smith-preflight/SKILL.md printed no 'review-converged $1' line, got: $out"
}
expect_probe() {
  out="$(cd "$REPO" && HOME="$TMPD/empty-home" CLAUDE_CONFIG_DIR="$TMPD/config" sh -c "$probe")"
  status=$?
  check_probe_output "$1" "$2" "CLAUDE_CONFIG_DIR set"
  out="$(cd "$REPO" && unset CLAUDE_CONFIG_DIR && HOME="$TMPD/home" sh -c "$probe")"
  status=$?
  check_probe_output "$1" "$2" "CLAUDE_CONFIG_DIR unset"
}

expect_script() {
  out="$(cd "$REPO" && sh "$ROOT/$PROBE_MARK" 2>&1)"
  printf '%s\n' "$out" | grep -q -E "^review-converged $1([: ]|\$)" \
    || fail "with $2, $PROBE_MARK printed no 'review-converged $1' line, got: $out"
}
# The command that smith-preflight/SKILL.md ran before the script took its place.
OLD_PROBE='node "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills/smith-review/scripts/review-receipt.mjs" check 2>&1 || true'
expect_same_as_old_command() {
  old="$(cd "$REPO" && HOME="$TMPD/empty-home" CLAUDE_CONFIG_DIR="$TMPD/config" sh -c "$OLD_PROBE")"
  new="$(cd "$REPO" && HOME="$TMPD/empty-home" CLAUDE_CONFIG_DIR="$TMPD/config" sh -c "$probe")"
  [ "$old" = "$new" ] \
    || fail "with $1 and CLAUDE_CONFIG_DIR set, the former command printed '$old' and the line of the skill printed '$new'"
  old="$(cd "$REPO" && unset CLAUDE_CONFIG_DIR && HOME="$TMPD/home" sh -c "$OLD_PROBE")"
  new="$(cd "$REPO" && unset CLAUDE_CONFIG_DIR && HOME="$TMPD/home" sh -c "$probe")"
  [ "$old" = "$new" ] \
    || fail "with $1 and CLAUDE_CONFIG_DIR unset, the former command printed '$old' and the line of the skill printed '$new'"
}

expect_script FAIL "no review receipt"
expect_probe FAIL "no review receipt"
expect_same_as_old_command "no review receipt"
(cd "$REPO" && node "$ROOT/$RECEIPT" write "$FULL_RECEIPT" >/dev/null) \
  || fail "review-receipt.mjs did not write the fixture receipt"
expect_script PASS "a written receipt"
expect_probe PASS "a written receipt"
expect_same_as_old_command "a written receipt"
commit_file later.txt 'later\n' later
expect_script FAIL "a receipt that a later commit made stale"
expect_probe FAIL "a receipt that a later commit made stale"
expect_same_as_old_command "a receipt that a later commit made stale"

echo "PASS: verify-review-receipt"
