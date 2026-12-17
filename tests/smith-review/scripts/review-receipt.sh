#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
SKILL="$HERE/../../../smith-review"
TOOL="$SKILL/scripts/review-receipt.mjs"

TMPD="$(scratch_folder)"
unset CLAUDECODE
fail() { echo "FAIL: $1"; exit 1; }

# The generic checker names no tool of any harness; a member owns those names.
if grep -q -E 'pr-review-toolkit|code-review|coderabbit|security-review|code-simplifier' "$SKILL"/scripts/review-receipt.mjs "$SKILL"/scripts/lib/review-receipt.mjs; then
  fail "the generic receipt code names a harness tool"
fi

LINE='alpha ran · beta NA:docs'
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
tool() { (cd "$REPO" && node "$TOOL" "$@"); }
expect_pass() {
  out=$(tool check "$@") || fail "expected PASS, got: $out"
  echo "$out" | grep -q "^review-converged PASS" || fail "expected a PASS line, got: $out"
}
expect_fail() {
  reason="$1"
  shift
  out=$(tool check "$@") && fail "expected FAIL, got: $out"
  echo "$out" | grep -q "^review-converged FAIL:$reason" || fail "expected a FAIL line for '$reason', got: $out"
}
expect_refused() {
  out=$(tool write "$1" 2>&1) && fail "expected a refusal naming '$2', got: $out"
  echo "$out" | grep -q -F -- "$2" || fail "expected the refusal to name '$2', got: $out"
}

commit_file base.txt 'base\n' base
repo_git push -q -u origin main || fail "could not push main"
repo_git remote set-head origin main || fail "could not set the remote head"
git -C "$REPO" switch -q -c feature || fail "could not switch to feature"
commit_file feature.py 'def f():\n    return 1\n' feature

expect_fail "receipt missing"
expect_refused '' 'no entries'
expect_refused 'alpha' 'unreadable entry "alpha"'
expect_refused 'alpha ran · beta NA:' 'unreadable entry "beta NA:"'
expect_refused 'alpha ran:x' 'alpha takes plain "ran"'
tool write "$LINE" >/dev/null || fail "a receipt of tools that no member names should be written"
expect_pass

receipts="$(git -C "$REPO" rev-parse --path-format=absolute --git-common-dir)/smith-review-receipts"
change_id="$(ls "$receipts")"
receipt_file="$receipts/$change_id"
cp "$receipt_file" "$TMPD/saved"
printf '{"changeId":"%s","receipt":"alpha"}\n' "$change_id" > "$receipt_file"
expect_fail "receipt incomplete"
printf '{"changeId":"another","receipt":"%s"}\n' "$LINE" > "$receipt_file"
expect_fail "receipt mismatched"
cp "$TMPD/saved" "$receipt_file"
expect_pass

echo dirty > "$REPO/untracked.txt"
tool write "$LINE" >/dev/null 2>&1 && fail "a receipt over a dirty tree should be refused"
expect_fail "uncommitted changes"
mv "$REPO/untracked.txt" "$(scratch_folder)"

repo_git commit -q --amend -m "feature, reworded" || fail "a fixture git step failed"
expect_pass
commit_file feature.py 'def f():\n    return 1\n\ndef g():\n    return 2\n' "second commit"
expect_fail "receipt missing"

git -C "$REPO" switch -q -c child || fail "a fixture git step failed"
commit_file child.txt 'child\n' child
expect_fail "receipt missing" --base feature
tool write "$LINE" --base feature >/dev/null || fail "a stacked receipt should be written"
expect_pass --base feature

# A profile file that does not parse stops every operation, with one line naming it.
mkdir -p "$TMPD/skills/smith-review-broken"
cp -R "$SKILL" "$TMPD/skills/smith-review"
printf '{"tools": [' > "$TMPD/skills/smith-review-broken/review-tools.json"
broken_tool() { (cd "$REPO" && node "$TMPD/skills/smith-review/scripts/review-receipt.mjs" "$@" 2>&1); }
for operation in "check" "check --base feature" "write alpha"; do
  out=$(broken_tool $operation) && fail "a profile that does not parse should stop '$operation', got: $out"
  echo "$out" | grep -q "smith-review-broken/review-tools.json is unreadable" || fail "the stop should name the profile file, got: $out"
  [ "$(echo "$out" | wc -l)" -eq 1 ] || fail "the stop should be one line, got: $out"
done

out=$(cd "$TMPD" && node "$TOOL" check) && fail "check outside a work tree should fail, got: $out"
echo "$out" | grep -q "^review-converged FAIL:not inside a git work tree" || fail "outside a work tree should say so, got: $out"

echo "PASS: review-receipt"
