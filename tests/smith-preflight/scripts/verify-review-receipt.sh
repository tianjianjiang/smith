#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
. "$HERE/../../../tools/test/helpers/skill-line.sh"
. "$HERE/../../../tools/test/helpers/skill-links.sh"
ROOT="$(cd "$HERE/../../.." && pwd)"
PREFLIGHT="$ROOT/smith-preflight/SKILL.md"
PROBE_MARK='smith-preflight/scripts/verify-review-receipt.sh'
LINE_MARK="\${CLAUDE_SKILL_DIR}/${PROBE_MARK#smith-preflight/}"
RECEIPT='smith-review/scripts/review-receipt.mjs'
FULL_RECEIPT='coderabbit ran · /code-review ran · pr-review-toolkit:review-pr ran:code-reviewer,comment-analyzer · security-review NA:docs · code-simplifier NA:docs'

fail() { echo "FAIL: verify-review-receipt: $1"; exit 1; }

[ -r "$PREFLIGHT" ] || fail "cannot read smith-preflight/SKILL.md"
case "$(grep -F -- "$LINE_MARK" "$PREFLIGHT" | grep -c -F -- '!`')" in
  0) fail "smith-preflight/SKILL.md no longer runs $PROBE_MARK" ;;
  1) ;;
  *) fail "smith-preflight/SKILL.md runs $PROBE_MARK on more than one line" ;;
esac
probe="$(grep -F -- "$LINE_MARK" "$PREFLIGHT" | grep -F -- '!`' | sed -n 's/^.*!`\(.*\)`$/\1/p')"
[ -n "$probe" ] \
  || fail "the $PROBE_MARK line is not a !\`command\` live-state probe"

GRANT="Bash(sh *$PROBE_MARK*)"
grep -m 1 '^allowed-tools:' "$PREFLIGHT" | grep -q -F -- "$GRANT" \
  || fail "the allowed-tools line of smith-preflight/SKILL.md does not grant $GRANT, so the probe cannot run in the normal permission mode"

TMPD="$(scratch_folder)" && [ -d "$TMPD" ] || fail "mktemp could not create a fixture folder"
mkdir -p "$TMPD/skills" || fail "could not create the skills fixture folder"
for probed_skill in smith-preflight smith-review smith-review-claude; do
  cp -R "$ROOT/$probed_skill" "$TMPD/skills/" \
    || fail "could not copy $probed_skill into the fixture"
done
make_skill_links "$TMPD/linked" "$ROOT" smith-preflight smith-review smith-review-claude || fail "could not link the skill folders"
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
  out="$(cd "$REPO" && run_skill_line "$probe" "$TMPD/skills/smith-preflight")"
  status=$?
  check_probe_output "$1" "$2" "the skill folder of the fixture"
  out="$(cd "$REPO" && run_skill_line "$probe" "$TMPD/linked/skills/preflight")"
  status=$?
  check_probe_output "$1" "$2" "a link to the skill folder"
}

expect_script() {
  out="$(cd "$REPO" && sh "$ROOT/$PROBE_MARK" 2>&1)"
  printf '%s\n' "$out" | grep -q -E "^review-converged $1([: ]|\$)" \
    || fail "with $2, $PROBE_MARK printed no 'review-converged $1' line, got: $out"
}
expect_script FAIL "no review receipt"
expect_probe FAIL "no review receipt"
(cd "$REPO" && node "$ROOT/$RECEIPT" write "$FULL_RECEIPT" >/dev/null) \
  || fail "review-receipt.mjs did not write the fixture receipt"
expect_script PASS "a written receipt"
expect_probe PASS "a written receipt"
commit_file later.txt 'later\n' later
expect_script FAIL "a receipt that a later commit made stale"
expect_probe FAIL "a receipt that a later commit made stale"

echo "PASS: verify-review-receipt"
