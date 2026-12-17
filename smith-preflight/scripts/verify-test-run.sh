#!/bin/sh
# Print the tests-run-locally verdict for the checkout the caller stands in.
# Reads the record that `sh tools/test/run.sh --all` writes in the git folder;
# runs no test and changes nothing. A repository without tools/test/run.sh gets N/A.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE
fail() {
  echo "tests-run-locally FAIL:$1"
  exit 1
}
git_folder="$(git rev-parse --absolute-git-dir 2> /dev/null)" || fail "not a git checkout"
top="$(git rev-parse --show-toplevel 2> /dev/null)" || fail "no working tree"
if [ ! -e "$top/tools/test/run.sh" ]; then
  echo "tests-run-locally N/A:no-runner"
  exit 0
fi
record="$git_folder/smith-test-run"
[ -r "$record" ] || fail "no record; run sh tools/test/run.sh --all"
snapshot="$(cat "$record" 2> /dev/null)" || fail "no record; run sh tools/test/run.sh --all"
field() { printf '%s\n' "$snapshot" | sed -n "s/^$1=//p" | head -n 1; }
changes="$(git status --porcelain -uall 2> /dev/null)" || fail "git status failed"
[ -z "$changes" ] || fail "uncommitted changes the record cannot name"
head_tree="$(git rev-parse 'HEAD^{tree}' 2> /dev/null)" || fail "no commit to name"
[ "$(field tree)" = "$head_tree" ] || fail "other tree; the last full run tested another tree, run sh tools/test/run.sh --all"
[ "$(field platform)" = "$(uname -s)" ] || fail "other platform ($(field platform)); run sh tools/test/run.sh --all here"
[ "$(field result)" = PASS ] || fail "failed run ($(field reason)); run sh tools/test/run.sh --all"
echo "tests-run-locally PASS — full run passed on $(field platform) at $(field ended) for this tree"
