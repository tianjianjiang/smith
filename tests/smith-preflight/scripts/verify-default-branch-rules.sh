#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
ROOT="$(cd "$HERE/../../.." && pwd)"
PREFLIGHT="$ROOT/smith-preflight/SKILL.md"
PROBE_MARK='smith-preflight/scripts/verify-default-branch-rules.sh'
PROBE="$ROOT/$PROBE_MARK"
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE

fail() { echo "FAIL: verify-default-branch-rules: $1"; exit 1; }

[ -r "$PREFLIGHT" ] || fail "cannot read smith-preflight/SKILL.md"
[ -r "$PROBE" ] || fail "the probe $PROBE_MARK does not exist"

TMPD="$(scratch_folder)" && [ -d "$TMPD" ] || fail "mktemp could not create a fixture folder"
BIN="$TMPD/bin"
NOGH="$TMPD/nogh"
NOGIT="$TMPD/nogit"
LOG="$TMPD/gh-log"
mkdir -p "$BIN" "$NOGH" "$NOGIT" "$TMPD/work"
for tool in sh sed grep awk head tr cat od sort wc; do
  path="$(command -v "$tool")" && ln -s "$path" "$NOGH/$tool" && ln -s "$path" "$NOGIT/$tool"
done

cat > "$BIN/gh" <<'EOF'
#!/bin/sh
printf '%s\n' "$*" >> "$STUB_LOG"
printf '%s %s\n' "${GH_REPO-unset}" "${GH_HOST-unset}" >> "$STUB_LOG.env"
case "$*" in
  *rules/branches/*) call=rules ;;
  *contents/.github/workflows*) call=contents ;;
  *) call=branch ;;
esac
if ! command -v git > /dev/null 2>&1; then
  echo 'unable to expand placeholder in path: unable to find git executable in PATH; please install git before retrying' >&2
  exit 1
fi
if [ "$STUB_FAIL_CALL" = "$call" ]; then
  printf '%s\n' "$STUB_FAIL_TEXT" >&2
  exit "${STUB_FAIL_STATUS:-1}"
fi
case "$call" in
  branch) printf '%s\n' "$STUB_BRANCH" ;;
  rules) cat "$STUB_RULES" ;;
  contents) cat "$STUB_CONTENTS" ;;
esac
EOF
chmod +x "$BIN/gh"
cp "$BIN/gh" "$NOGIT/gh"

cat > "$TMPD/smith.rules" <<'EOF'
required_status_checks
required_status_checks.do_not_enforce_on_create=false
required_status_checks.required_status_checks=[{"context":"check"},{"context":"action"}]
required_status_checks.strict_required_status_checks_policy=true
pull_request
pull_request.allowed_merge_methods=["squash"]
pull_request.dismiss_stale_reviews_on_push=false
pull_request.require_code_owner_review=false
pull_request.require_extra_approval_for_unattributed_changes=true
pull_request.require_last_push_approval=false
pull_request.required_approving_review_count=0
pull_request.required_review_thread_resolution=true
pull_request.required_reviewers=[]
required_signatures
deletion
non_fast_forward
EOF
sed '1,4d' "$TMPD/smith.rules" > "$TMPD/nostatus.rules"
: > "$TMPD/empty.rules"
printf 'ci.yml\nactions.lock\n' > "$TMPD/ci.contents"
printf 'ci.yaml\n' > "$TMPD/ciyaml.contents"
printf 'README.md\n' > "$TMPD/readme.contents"
printf '<html>surprise</html>\n' > "$TMPD/garbage.rules"

SMITH_NAMES='required_status_checks, pull_request, required_signatures, deletion, non_fast_forward'
STATUS=0
OUT=''

probe() {
  : > "$LOG"
  OUT="$(cd "$TMPD/work" && PATH="$BIN:$PATH" STUB_LOG="$LOG" STUB_BRANCH="${BRANCH-main}" STUB_RULES="$1" \
    STUB_CONTENTS="$2" STUB_FAIL_CALL="$FAIL_CALL" STUB_FAIL_TEXT="$FAIL_TEXT" STUB_FAIL_STATUS="$FAIL_STATUS" sh "$PROBE" 2>&1)"
  STATUS=$?
}
reset() { FAIL_CALL=''; FAIL_TEXT=''; FAIL_STATUS=1; BRANCH=main; }

expect() { # name, status, line
  [ "$STATUS" = "$2" ] || fail "$1: expected exit $2, got $STATUS: $OUT"
  [ "$OUT" = "$3" ] || fail "$1: expected '$3', got '$OUT'"
}
calls() { # name, number of gh calls
  [ "$(wc -l < "$LOG" | tr -d ' ')" = "$2" ] || fail "$1: expected $2 gh calls, got: $(cat "$LOG")"
}

reset
probe "$TMPD/smith.rules" "$TMPD/ci.contents"
expect "smith's rules pass" 0 "default-branch-rules PASS — rules apply to main: $SMITH_NAMES"
calls "a rule set with required_status_checks needs two calls" 2

{ cat "$TMPD/smith.rules"; printf 'copilot_code_review\ncopilot_code_review.review_on_push=false\n'; } > "$TMPD/six.rules"
probe "$TMPD/six.rules" "$TMPD/ci.contents"
expect "more than the required rules pass" 0 "default-branch-rules PASS — rules apply to main: $SMITH_NAMES, copilot_code_review"

{ cat "$TMPD/smith.rules"; printf 'deletion\nnon_fast_forward\n'; } > "$TMPD/twice.rules"
probe "$TMPD/twice.rules" "$TMPD/ci.contents"
expect "a rule type held by two rulesets is listed once" 0 "default-branch-rules PASS — rules apply to main: $SMITH_NAMES"

sed -n '5,13p' "$TMPD/smith.rules" > "$TMPD/pull-request.block"
{ cat "$TMPD/smith.rules"; sed 's/^pull_request.allowed_merge_methods=.*/pull_request.allowed_merge_methods=["merge","squash","rebase"]/' "$TMPD/pull-request.block"; } > "$TMPD/second.rules"
probe "$TMPD/second.rules" "$TMPD/ci.contents"
expect "a second rule of a type with a differing value gets its note" 0 "default-branch-rules PASS — rules apply to main: $SMITH_NAMES; note: pull_request.allowed_merge_methods is [\"merge\",\"squash\",\"rebase\"], recommended [\"squash\"]"
{ sed 's/^pull_request.allowed_merge_methods=.*/pull_request.allowed_merge_methods=["merge","squash"]/' "$TMPD/smith.rules"; sed 's/^pull_request.allowed_merge_methods=.*/pull_request.allowed_merge_methods=["merge","squash"]/' "$TMPD/pull-request.block"; } > "$TMPD/samedifference.rules"
probe "$TMPD/samedifference.rules" "$TMPD/ci.contents"
expect "the same difference in two rules is one note" 0 "default-branch-rules PASS — rules apply to main: $SMITH_NAMES; note: pull_request.allowed_merge_methods is [\"merge\",\"squash\"], recommended [\"squash\"]"

{ cat "$TMPD/smith.rules"; printf 'pull_request\npull_request.allowed_merge_methods=["squash"]\n'; } > "$TMPD/sparse.rules"
probe "$TMPD/sparse.rules" "$TMPD/ci.contents"
SPARSE_NOTES='; note: pull_request.required_review_thread_resolution is absent, recommended true; note: pull_request.required_approving_review_count is absent, recommended 0'
expect "a parameter missing from a second rule of a type is a note" 0 "default-branch-rules PASS — rules apply to main: $SMITH_NAMES$SPARSE_NOTES"
{ cat "$TMPD/sparse.rules"; printf 'pull_request\npull_request.allowed_merge_methods=["squash"]\n'; } > "$TMPD/sparser.rules"
probe "$TMPD/sparser.rules" "$TMPD/ci.contents"
expect "the same absence in two rules is one note" 0 "default-branch-rules PASS — rules apply to main: $SMITH_NAMES$SPARSE_NOTES"

probe "$TMPD/nostatus.rules" "$TMPD/ci.contents"
expect "no required_status_checks with a workflow fails" 1 "default-branch-rules FAIL:missing-rules(required_status_checks)"
calls "an absent required_status_checks needs three calls" 3
grep -q 'contents/.github/workflows?ref=main' "$LOG" || fail "the workflow listing is not read from the default branch: $(cat "$LOG")"

probe "$TMPD/nostatus.rules" "$TMPD/ciyaml.contents"
expect "a .yaml workflow counts" 1 "default-branch-rules FAIL:missing-rules(required_status_checks)"

NOCI='default-branch-rules PASS — rules apply to main: pull_request, required_signatures, deletion, non_fast_forward; note: no CI, so no required_status_checks'
probe "$TMPD/nostatus.rules" "$TMPD/readme.contents"
expect "no workflow file is a note, not a failure" 0 "$NOCI"
FAIL_CALL=contents FAIL_TEXT='{"message":"Not Found","status":"404"}
gh: Not Found (HTTP 404)'
probe "$TMPD/nostatus.rules" "$TMPD/readme.contents"
expect "no workflow folder (404) is a note, not a failure" 0 "$NOCI"
reset

probe "$TMPD/empty.rules" "$TMPD/ci.contents"
expect "no rule at all with a workflow names the five" 1 "default-branch-rules FAIL:missing-rules(deletion,non_fast_forward,pull_request,required_signatures,required_status_checks)"
probe "$TMPD/empty.rules" "$TMPD/readme.contents"
expect "no rule at all without a workflow names the four" 1 "default-branch-rules FAIL:missing-rules(deletion,non_fast_forward,pull_request,required_signatures)"
grep -v -x -e deletion "$TMPD/nostatus.rules" > "$TMPD/nodeletion.rules"
probe "$TMPD/nodeletion.rules" "$TMPD/readme.contents"
expect "a missing name fails even without CI" 1 "default-branch-rules FAIL:missing-rules(deletion)"

sed 's/^pull_request.allowed_merge_methods=.*/pull_request.allowed_merge_methods=["merge","squash"]/' "$TMPD/smith.rules" > "$TMPD/merge.rules"
probe "$TMPD/merge.rules" "$TMPD/ci.contents"
expect "a differing value is a note" 0 "default-branch-rules PASS — rules apply to main: $SMITH_NAMES; note: pull_request.allowed_merge_methods is [\"merge\",\"squash\"], recommended [\"squash\"]"

sed -e 's/^required_status_checks.strict_required_status_checks_policy=.*/required_status_checks.strict_required_status_checks_policy=false/' \
  -e 's/^pull_request.required_review_thread_resolution=.*/pull_request.required_review_thread_resolution=false/' \
  -e 's/^pull_request.allowed_merge_methods=.*/pull_request.allowed_merge_methods=["rebase"]/' \
  -e 's/^pull_request.required_approving_review_count=.*/pull_request.required_approving_review_count=1/' "$TMPD/smith.rules" > "$TMPD/all.rules"
probe "$TMPD/all.rules" "$TMPD/ci.contents"
expect "four differing values give four notes in a fixed order" 0 "default-branch-rules PASS — rules apply to main: $SMITH_NAMES; note: required_status_checks.strict_required_status_checks_policy is false, recommended true; note: pull_request.required_review_thread_resolution is false, recommended true; note: pull_request.allowed_merge_methods is [\"rebase\"], recommended [\"squash\"]; note: pull_request.required_approving_review_count is 1, recommended 0"

grep -v '^pull_request.required_approving_review_count=' "$TMPD/smith.rules" > "$TMPD/absent.rules"
probe "$TMPD/absent.rules" "$TMPD/ci.contents"
expect "a missing parameter is a note" 0 "default-branch-rules PASS — rules apply to main: $SMITH_NAMES; note: pull_request.required_approving_review_count is absent, recommended 0"

sed -e 's/^pull_request.required_approving_review_count=.*/pull_request.required_approving_review_count=1/' "$TMPD/nostatus.rules" > "$TMPD/both.rules"
probe "$TMPD/both.rules" "$TMPD/readme.contents"
expect "value notes come before the no-CI note" 0 "default-branch-rules PASS — rules apply to main: pull_request, required_signatures, deletion, non_fast_forward; note: pull_request.required_approving_review_count is 1, recommended 0; note: no CI, so no required_status_checks"

for text in 'no git remotes found' \
  'none of the git remotes configured for this repository point to a known GitHub host.' \
  'failed to run git: fatal: not a git repository (or any of the parent directories): .git' \
  'unable to expand placeholder in path: no git remotes found'; do
  FAIL_CALL=branch FAIL_TEXT="$text"
  probe "$TMPD/smith.rules" "$TMPD/ci.contents"
  expect "'$text' is N/A" 0 "default-branch-rules N/A:no-github-remote"
done
reset

FAIL_CALL=branch FAIL_TEXT='unable to expand placeholder in path: fatal: unable to access .git/config: Permission denied'
probe "$TMPD/smith.rules" "$TMPD/ci.contents"
expect "an unreadable git configuration is FAIL, not N/A" 1 "default-branch-rules FAIL:unable to expand placeholder in path: fatal: unable to access .git/config: Permission denied"
reset

FAIL_CALL=branch FAIL_TEXT='To get started with GitHub CLI, please run:  gh auth login' FAIL_STATUS=4
probe "$TMPD/smith.rules" "$TMPD/ci.contents"
expect "exit 4 is not logged in" 1 "default-branch-rules FAIL:not-logged-in"
FAIL_CALL=rules FAIL_TEXT='Get "https://api.github.com/repos/o/r": dial tcp: connection refused' FAIL_STATUS=1
probe "$TMPD/smith.rules" "$TMPD/ci.contents"
expect "a network failure is FAIL with its line" 1 'default-branch-rules FAIL:Get "https://api.github.com/repos/o/r": dial tcp: connection refused'
FAIL_CALL=rules FAIL_TEXT='{"message":"Bad credentials","status":"401"}
gh: Bad credentials (HTTP 401)'
probe "$TMPD/smith.rules" "$TMPD/ci.contents"
expect "an HTTP 401 is FAIL with the last line" 1 "default-branch-rules FAIL:gh: Bad credentials (HTTP 401)"
FAIL_CALL=contents FAIL_TEXT='gh: Server Error (HTTP 500)'
probe "$TMPD/nostatus.rules" "$TMPD/readme.contents"
expect "a listing failure other than 404 is FAIL" 1 "default-branch-rules FAIL:gh: Server Error (HTTP 500)"
reset
probe "$TMPD/garbage.rules" "$TMPD/ci.contents"
expect "an unreadable answer is FAIL" 1 "default-branch-rules FAIL:unreadable-output"
BRANCH=''
probe "$TMPD/smith.rules" "$TMPD/ci.contents"
expect "an empty default branch is FAIL" 1 "default-branch-rules FAIL:unreadable-output"
reset

OUT="$(cd "$TMPD/work" && PATH="$NOGIT" STUB_LOG="$LOG" STUB_BRANCH=main STUB_RULES="$TMPD/smith.rules" STUB_CONTENTS="$TMPD/ci.contents" /bin/sh "$PROBE" 2>&1)"
STATUS=$?
expect "no git on PATH is FAIL with the text of gh" 1 "default-branch-rules FAIL:unable to expand placeholder in path: unable to find git executable in PATH; please install git before retrying"

reset
: > "$LOG.env"
GH_REPO=other/repo GH_HOST=other.example probe "$TMPD/nostatus.rules" "$TMPD/ci.contents"
[ "$(sort -u "$LOG.env")" = "unset unset" ] || fail "the probe let GH_REPO or GH_HOST reach gh: $(sort -u "$LOG.env")"
[ "$(wc -l < "$LOG.env" | tr -d ' ')" = 3 ] || fail "expected three gh calls with the environment unset"

BRANCH='release+stable'
probe "$TMPD/nostatus.rules" "$TMPD/ci.contents"
expect "a branch name with + is read" 1 "default-branch-rules FAIL:missing-rules(required_status_checks)"
grep -q 'rules/branches/release%2Bstable ' "$LOG" || fail "the branch is not percent-encoded in the rules path: $(cat "$LOG")"
grep -q 'ref=release%2Bstable ' "$LOG" || fail "the branch is not percent-encoded in the workflow query: $(cat "$LOG")"
BRANCH='release/v2'
probe "$TMPD/smith.rules" "$TMPD/ci.contents"
expect "a branch name with a slash is read" 0 "default-branch-rules PASS — rules apply to release/v2: $SMITH_NAMES"
grep -q 'rules/branches/release/v2 ' "$LOG" || fail "the slash of the branch is not kept in the rules path: $(cat "$LOG")"
for bad in 'a~b' 'a b' 'a:b' 'a^b' 'a?b' 'a*b' 'a[b' 'a\b'; do
  BRANCH="$bad"
  probe "$TMPD/smith.rules" "$TMPD/ci.contents"
  expect "a name git forbids ($bad) is unreadable" 1 "default-branch-rules FAIL:unreadable-output"
done
reset

OUT="$(cd "$TMPD/work" && PATH="$NOGH" STUB_LOG="$LOG" sh "$PROBE" 2>&1)"
STATUS=$?
expect "no gh on PATH is FAIL" 1 "default-branch-rules FAIL:no-gh"

reset
probe "$TMPD/nostatus.rules" "$TMPD/ci.contents"
while IFS= read -r line; do
  case "$line" in
    "api repos/{owner}/{repo}"*) ;;
    *) fail "a gh call that is not 'api repos/{owner}/{repo}...': $line" ;;
  esac
  case " $line " in
    *" -X "* | *" --method"* | *" --input"* | *" --field"* | *" -f "* | *" -F "* | *" --raw-field"*)
      fail "a gh call that is not a plain GET: $line" ;;
  esac
done < "$LOG"

FILTER="$(sed -n "s/^FILTER='\(.*\)'\$/\1/p" "$PROBE")"
[ -n "$FILTER" ] || fail "the probe has no FILTER='...' line"
if command -v jq > /dev/null 2>&1; then
  cat > "$TMPD/answer.json" <<'EOF'
[{"parameters":{"do_not_enforce_on_create":false,"required_status_checks":[{"context":"check"},{"context":"action"}],"strict_required_status_checks_policy":true},"ruleset_id":1,"type":"required_status_checks"},{"parameters":{"allowed_merge_methods":["squash"],"dismiss_stale_reviews_on_push":false,"require_code_owner_review":false,"require_extra_approval_for_unattributed_changes":true,"require_last_push_approval":false,"required_approving_review_count":0,"required_review_thread_resolution":true,"required_reviewers":[]},"ruleset_id":2,"type":"pull_request"},{"ruleset_id":3,"type":"required_signatures"},{"ruleset_id":4,"type":"deletion"},{"ruleset_id":4,"type":"non_fast_forward"}]
EOF
  jq -r "$FILTER" "$TMPD/answer.json" > "$TMPD/filtered"
  cmp -s "$TMPD/filtered" "$TMPD/smith.rules" || fail "the probe's FILTER does not turn the answer into the canned lines: $(cat "$TMPD/filtered")"
else
  echo "SKIP: verify-default-branch-rules: jq is not installed, the FILTER case did not run"
fi

case "$(grep -F -- "$PROBE_MARK" "$PREFLIGHT" | grep -c -F -- '!`')" in
  0) fail "smith-preflight/SKILL.md does not run $PROBE_MARK" ;;
  1) ;;
  *) fail "smith-preflight/SKILL.md runs $PROBE_MARK on more than one line" ;;
esac
probe_line="$(grep -F -- "$PROBE_MARK" "$PREFLIGHT" | grep -F -- '!`' | sed -n 's/^.*!`\(.*\)`$/\1/p')"
[ -n "$probe_line" ] || fail "the $PROBE_MARK line is not a !\`command\` live-state probe"
GRANT="Bash(sh *$PROBE_MARK*)"
grep -m 1 '^allowed-tools:' "$PREFLIGHT" | grep -q -F -- "$GRANT" \
  || fail "the allowed-tools line of smith-preflight/SKILL.md does not grant $GRANT"
grep -q '^- \*\*default-branch-rules\*\* — machine' "$PREFLIGHT" \
  || fail "the Checks list of smith-preflight/SKILL.md has no machine entry default-branch-rules"
grep -q '^\*\*default-branch-rules\.\*\*' "$PREFLIGHT" \
  || fail "smith-preflight/SKILL.md has no default-branch-rules paragraph"
grep -q 'default-branch-rules PASS' "$PREFLIGHT" \
  || fail "the verdict example of smith-preflight/SKILL.md does not show default-branch-rules"

mkdir -p "$TMPD/config/skills" "$TMPD/empty-home" "$TMPD/home/.claude/skills"
cp -R "$ROOT/smith-preflight" "$TMPD/config/skills/" || fail "could not copy smith-preflight into the config fixture"
cp -R "$ROOT/smith-preflight" "$TMPD/home/.claude/skills/" || fail "could not copy smith-preflight into the HOME fixture"
reset
: > "$LOG"
OUT="$(cd "$TMPD/work" && PATH="$BIN:$PATH" STUB_LOG="$LOG" STUB_BRANCH=main STUB_RULES="$TMPD/smith.rules" STUB_CONTENTS="$TMPD/ci.contents" \
  HOME="$TMPD/empty-home" CLAUDE_CONFIG_DIR="$TMPD/config" sh -c "$probe_line")"
[ "$OUT" = "default-branch-rules PASS — rules apply to main: $SMITH_NAMES" ] \
  || fail "the line of the skill with CLAUDE_CONFIG_DIR set printed: $OUT"
OUT="$(cd "$TMPD/work" && PATH="$BIN:$PATH" STUB_LOG="$LOG" STUB_BRANCH=main STUB_RULES="$TMPD/smith.rules" STUB_CONTENTS="$TMPD/ci.contents" \
  HOME="$TMPD/home" sh -c "unset CLAUDE_CONFIG_DIR; $probe_line")"
[ "$OUT" = "default-branch-rules PASS — rules apply to main: $SMITH_NAMES" ] \
  || fail "the line of the skill with CLAUDE_CONFIG_DIR unset printed: $OUT"

echo "PASS: verify-default-branch-rules"
