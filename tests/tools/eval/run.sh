#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
ROOT="$(cd "$HERE/../../.." && pwd)"
RUN="$ROOT/tools/eval/run.sh"
TMPD="$(scratch_folder)"
fail() { echo "FAIL: $1"; exit 1; }
pass() { echo "PASS: eval run - $1"; }

[ -f "$RUN" ] || fail "tools/eval/run.sh does not exist"
LIST="$TMPD/list"
sh "$RUN" --list > "$LIST" 2>&1 || fail "EV-3: --list must exit 0, got: $(cat "$LIST")"

ENFORCE=evals/smith-ctx-claude/scripts/enforce-clear.sh
DESIGN=evals/smith-ctx-claude/references/auto-context-reset
grep -q "^live	$ENFORCE/auto-context-reset.live-eval.mjs	auto-context-reset.json$" "$LIST" ||
  fail "EV-1: the enforce-clear live evaluation must be listed with its record"
grep -q "^classifier	evals/smith-ctx-claude/scripts/exit-plan-mode-guard.mjs/exit-plan-mode-guard.classifier-eval.sh	-$" "$LIST" ||
  fail "EV-1: the classifier evaluation must be listed under its subject"
pass "EV-1 evaluations sit at the path of their subject"

[ "$(grep -c '^live	' "$LIST")" = 11 ] || fail "EV-3: eleven live evaluations expected, got $(grep -c '^live	' "$LIST")"
[ "$(grep -c '^classifier	' "$LIST")" = 1 ] || fail "EV-3: one classifier evaluation expected"
cases=$(ls "$ROOT"/evals/*/SKILL.md/skill-trigger.json | wc -l | tr -d ' ')
[ "$cases" -gt 0 ] || fail "EV-5: no skill-trigger case file under evals/"
[ "$(grep -c '^skill-trigger	' "$LIST")" = "$cases" ] || fail "EV-3: every skill-trigger case file must be listed"
awk -F'	' '$2 !~ /^evals\// { bad = 1 } END { exit bad }' "$LIST" || fail "EV-3: a listed path lies outside evals/"
pass "EV-3 --list names every evaluation"

dir="$TMPD/behaviour"
mkdir -p "$dir/evals/x/SKILL.md" "$dir/tools/eval"
for name in eval.yaml baseline.eval.yaml skill-trigger.json notes.txt; do printf 'x\n' > "$dir/evals/x/SKILL.md/$name"; done
mkdir -p "$dir/evals/.deprecated/x/SKILL.md"
for name in eval.yaml skill-trigger.json; do printf 'x\n' > "$dir/evals/.deprecated/x/SKILL.md/$name"; done
mkdir -p "$dir/evals/x/SKILL.md/fixtures/evals/y/SKILL.md"
for name in eval.yaml baseline.eval.yaml skill-trigger.json; do printf 'x\n' > "$dir/evals/x/SKILL.md/fixtures/evals/y/SKILL.md/$name"; done
cp "$RUN" "$dir/tools/eval/run.sh"
git -C "$dir" init -q
git -C "$dir" add -A
sh "$dir/tools/eval/run.sh" --list > "$TMPD/behaviour.out" 2>&1 || fail "EV-10: --list must exit 0 on a tree with behaviour cases, got: $(cat "$TMPD/behaviour.out")"
printf 'behaviour\tevals/.deprecated/x/SKILL.md/eval.yaml\t-\nskill-trigger\tevals/.deprecated/x/SKILL.md/skill-trigger.json\t-\nbehaviour\tevals/x/SKILL.md/baseline.eval.yaml\t-\nbehaviour\tevals/x/SKILL.md/eval.yaml\t-\nskill-trigger\tevals/x/SKILL.md/skill-trigger.json\t-\n' > "$TMPD/behaviour.want"
cmp -s "$TMPD/behaviour.out" "$TMPD/behaviour.want" || fail "EV-10: --list must print each behaviour case file with kind behaviour and nothing for other files or for a file nested in another evaluation's folder, got: $(cat "$TMPD/behaviour.out")"
pass "EV-10 --list names a behaviour case file with its own kind"

for name in host-clear-reset orca-clear-reset orca-launch-variants orca-session-reset-conditions orca-terminal-identity t3-fresh-context chat-cli-sync background-dispatch-fresh-session; do
  grep -q "^live	$DESIGN/$name.live-eval.mjs	" "$LIST" || fail "EV-4: $name must be listed under $DESIGN"
done
pass "EV-4 subjectless evaluations sit in the folder of the design"

sh "$RUN" --check > "$TMPD/check" 2>&1 || fail "EV-2: --check must exit 0, got: $(cat "$TMPD/check")"
grep -q '"RECORD_PATH\|RECORD_PATH = join(HERE, "records"' "$ROOT/$ENFORCE/auto-context-reset.live-eval.mjs" && fail "EV-2: the record must sit beside the evaluation, not in records/"
[ -f "$ROOT/$ENFORCE/auto-context-reset.json" ] || fail "EV-2: the record must sit in the folder of its evaluation"
pass "EV-2 records beside, checksums verify"

dir="$TMPD/damaged"
mkdir -p "$dir/evals/x"
printf '{}\n' > "$dir/evals/x/a.json"
printf '%s  a.json\n' 0000000000000000000000000000000000000000000000000000000000000000 > "$dir/evals/x/SHA256SUMS"
mkdir -p "$dir/tools/eval"
cp "$RUN" "$dir/tools/eval/run.sh"
git -C "$dir" init -q
git -C "$dir" add -A
sh "$dir/tools/eval/run.sh" --check > "$TMPD/damaged.out" 2>&1 && fail "EV-2: --check must fail on a record whose checksum differs"
pass "EV-2 --check fails on a damaged record"

mkdir -p "$TMPD/bin"
printf '#!/bin/sh\nprintf "%%s\\n" "$@"\n' > "$TMPD/bin/node"
chmod +x "$TMPD/bin/node"
out=$(PATH="$TMPD/bin:$PATH" sh "$RUN" behaviour --help 2>&1) || fail "EV-6: behaviour must exit 0 with the stub, got: $out"
[ "$out" = "$ROOT/smith-skills/scripts/behaviour-eval.mjs
--help" ] || fail "EV-6: behaviour must pass the arguments unchanged, got: $out"
out=$(PATH="$TMPD/bin:$PATH" sh "$RUN" skill-trigger compare a b 2>&1) || fail "EV-6: skill-trigger must exit 0 with the stub"
[ "$out" = "$ROOT/smith-ctx-claude/scripts/skill-trigger-eval.mjs
compare
a
b" ] || fail "EV-6: skill-trigger must pass the arguments unchanged, got: $out"
pass "EV-6 existing runners are reached through the entry point"

out=$(env -u SMITH_LIVE_CONTEXT_RESET_EVAL sh "$RUN" "$DESIGN/host-clear-reset.live-eval.mjs" 2>&1) || fail "EV-7: a live evaluation without the switch must exit 0, got: $out"
case "$out" in SKIP:*) ;; *) fail "EV-7: output must start with SKIP:, got: $out" ;; esac
sh "$RUN" evals/nothing.txt > "$TMPD/unknown" 2>&1 && fail "EV-7: a path that is no evaluation must be refused"
pass "EV-7 no paid run by default"

TESTS="$TMPD/tests"
sh "$ROOT/tools/test/run.sh" --list > "$TESTS" 2>&1 || fail "EV-8: the test runner --list must exit 0, got: $(cat "$TESTS")"
grep -E 'live-eval\.mjs|classifier-eval\.sh|skill-trigger\.json' "$TESTS" && fail "EV-8: the test runner lists an evaluation"
grep -F "$ROOT/evals/" "$TESTS" && fail "EV-8: the test runner lists a file under evals/"
grep -q '/tests/evals/smith-ctx-claude/references/auto-context-reset/dispatch-background-session-on-stop.sh$' "$TESTS" ||
  fail "EV-8: the test of a moved hook fixture must still be listed"
pass "EV-8 evaluations are not tests"

old_records="scripts/tests/rec""ords"
old_cases="smith-ctx-claude/ev""als"
hits=$(git -C "$ROOT" grep -n -e "$old_records" -e "$old_cases" -- . ':!docs/tools/test' ':!docs/tools/eval' ':!tests/tools/eval' ':!docs/.deprecated' ':!docs/smith-ctx-claude/plan.md' ':!docs/skill-atomization/plan.md' || true)
[ -z "$hits" ] || fail "EV-9: stale path left: $hits"
pass "EV-9 no stale path"
