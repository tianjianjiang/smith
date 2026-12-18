#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../tools/test/helpers/scratch.sh"
TOOL="$HERE/../../smith-review/scripts/review-receipt.mjs"
TOOLS_FILE="$HERE/../../smith-review-claude/review-tools.json"

TMPD="$(scratch_folder)"
unset CLAUDECODE
fail() { echo "FAIL: $1"; exit 1; }

receipt_with_review_pr() { printf 'coderabbit ran · /code-review ran · pr-review-toolkit:review-pr %s · security-review NA:docs · code-simplifier NA:docs' "$1"; }
FULL_RECEIPT="$(receipt_with_review_pr 'ran:code-reviewer,comment-analyzer')"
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
  receipt="$1"
  problem="$2"
  out=$(tool write "$receipt" 2>&1) && fail "expected a refusal naming '$problem', got: $out"
  echo "$out" | grep -q -F -- "$problem" || fail "expected the refusal to name '$problem', got: $out"
}

commit_file base.txt 'base\n' base
repo_git push -q -u origin main || fail "could not push main"
repo_git remote set-head origin main || fail "could not set the remote head"
git -C "$REPO" switch -q -c feature || fail "could not switch to feature"
commit_file feature.py 'def f():\n    return 1\n' feature

node -e 'const t = JSON.parse(require("fs").readFileSync(process.argv[1], "utf-8")); process.exit(t.tools.length === 5 && t.agentTool && t.agents.includes(t.alwaysRunAgent) ? 0 : 1)' "$TOOLS_FILE" || fail "review-tools.json of smith-review-claude does not list the five tools and the agents"
expect_fail "receipt missing"
out=$(CLAUDECODE=1 tool write 'alpha ran' 2>&1) && fail "in Claude Code a line of unknown tools should be refused, got: $out"
echo "$out" | grep -q -F 'coderabbit has no' || fail "the refusal should name the missing tool, got: $out"
expect_refused 'coderabbit ran · alpha ran' '/code-review has no "ran" or "NA:«reason»"'
tool write 'coderabbit ran' >/dev/null 2>&1 && fail "an incomplete receipt line should be refused"
tool write "$FULL_RECEIPT · security-review NA:" >/dev/null 2>&1 && fail "an entry without a reason should be refused"
expect_refused "$(receipt_with_review_pr ran)" 'must name the agents that ran'
expect_refused "$(receipt_with_review_pr ran:)" 'must name the agents that ran'
expect_refused "$(receipt_with_review_pr ran:code-reviewer,nonsense-agent)" 'names unknown agent "nonsense-agent"'
expect_refused "$(receipt_with_review_pr ran:comment-analyzer)" 'must include code-reviewer'
expect_refused "$(receipt_with_review_pr ran:,code-reviewer)" 'has an empty agent name'
out=$(tool write "$(receipt_with_review_pr ran:,,code-reviewer)" 2>&1)
echo "$out" | grep -q -F 'names an agent twice' && fail "empty agent names should not be reported as a repeated agent, got: $out"
expect_refused "$(receipt_with_review_pr ran:code-reviewer,code-reviewer)" 'names an agent twice'
expect_refused "$(receipt_with_review_pr ran:code-reviewer,simplifier)" 'names unknown agent "simplifier"'
expect_refused 'coderabbit ran · /code-review ran · security-review NA:docs · code-simplifier NA:docs' 'pr-review-toolkit:review-pr has no "ran:«agent,…»" or "NA:«reason»"'
expect_refused 'coderabbit ran · /code-review ran:code-reviewer · pr-review-toolkit:review-pr ran:code-reviewer · security-review NA:docs · code-simplifier NA:docs' '/code-review takes plain "ran", not an agent list'
echo dirty > "$REPO/untracked.txt"
tool write "$FULL_RECEIPT" >/dev/null 2>&1 && fail "a receipt over a dirty tree should be refused"
mv "$REPO/untracked.txt" "$(scratch_folder)"

tool write "$(receipt_with_review_pr NA:unavailable)" >/dev/null || fail "review-pr NA:«reason» over a clean tree should be written"
expect_pass
CLAUDECODE=1 tool write "$FULL_RECEIPT" >/dev/null || fail "a merged-history receipt should be written in Claude Code"
expect_pass
tool write "$(receipt_with_review_pr ran:code-reviewer,comment-analyzer,pr-test-analyzer,silent-failure-hunter,type-design-analyzer,code-simplifier)" >/dev/null || fail "review-pr naming all six toolkit agents, its code-simplifier included, should be written"
tool write "$FULL_RECEIPT" >/dev/null || fail "a complete receipt over a clean tree should be written"
expect_pass
echo dirty > "$REPO/untracked.txt"
expect_fail "uncommitted changes"
mv "$REPO/untracked.txt" "$(scratch_folder)"

receipts="$(git -C "$REPO" rev-parse --path-format=absolute --git-common-dir)/smith-review-receipts"
change_id="$(ls "$receipts")"
receipt_file="$receipts/$change_id"
cp "$receipt_file" "$TMPD/saved"
: > "$receipt_file"
expect_fail "receipt missing"
printf '{"changeId":"%s","receipt":"coderabbit ran"}\n' "$change_id" > "$receipt_file"
expect_fail "receipt incomplete"
printf '{"changeId":"%s","receipt":"%s"}\n' "$change_id" "$(receipt_with_review_pr ran)" > "$receipt_file"
expect_fail "receipt incomplete"
printf '{"changeId":"another","receipt":"%s"}\n' "$FULL_RECEIPT" > "$receipt_file"
expect_fail "receipt mismatched"
cp "$TMPD/saved" "$receipt_file"
expect_pass

repo_git commit -q --amend -m "feature, reworded" || fail "a fixture git step failed"
expect_pass
commit_file feature.py 'def f():\n    return 1\n\ndef g():\n    return 2\n' "split commit"
expect_fail "receipt missing"
repo_git reset -q --hard HEAD~1 || fail "a fixture git step failed"
expect_pass

git -C "$REPO" switch -q main || fail "a fixture git step failed"
commit_file other.txt 'moves main\n' "moves main"
repo_git push -q origin main || fail "a fixture git step failed"
git -C "$REPO" switch -q feature || fail "a fixture git step failed"
repo_git rebase -q main || fail "rebase onto the new main failed"
expect_pass

printf 'def f():\n  return 1\n' > "$REPO/feature.py"
repo_git add feature.py || fail "a fixture git step failed"
repo_git commit -q --amend --no-edit || fail "a fixture git step failed"
expect_fail "receipt missing"
tool write "$FULL_RECEIPT" >/dev/null || fail "re-indent receipt should be written"
expect_pass

git -C "$REPO" switch -q -c child || fail "a fixture git step failed"
commit_file child.txt 'child\n' child
expect_fail "receipt missing" --base feature
tool write "$FULL_RECEIPT" --base feature >/dev/null || fail "a stacked receipt should be written"
expect_pass --base feature
expect_fail "receipt missing"

out=$(cd "$TMPD" && node "$TOOL" check) && fail "check outside a work tree should fail, got: $out"
echo "$out" | grep -q "^review-converged FAIL:not inside a git work tree" || fail "outside a work tree should say so, got: $out"

echo "PASS: review-tools"
