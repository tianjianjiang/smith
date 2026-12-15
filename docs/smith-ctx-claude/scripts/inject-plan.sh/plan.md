# Plan: plan-injection test and Stop hook fixtures under the runner

Source: `intent.md` and `spec.md` in this folder.

## Files that change

- `smith-ctx-claude/scripts/test-inject-plan.sh` moves to
  `tests/smith-ctx-claude/scripts/inject-plan.sh` (`git mv`); inside it: the
  `SCRIPT_DIR` line, an `unset` of `CLAUDE_JOB_DIR`, the guard and `SKIP`
  line around Tests 23 to 31, `TOTAL`, Test 110 and two header lines.
- `smith-ctx-claude/scripts/tests/erasing-calls.allowlist`: the entries that
  name the file follow it.
- New: `tests/evals/smith-ctx-claude/references/auto-context-reset/dispatch-background-session-on-stop.sh`
  and `orca-stop-hook-clear.sh`.
- `docs/tools/test/plan.md`: a dated line in the stack five section.
- this folder.

## Order of work

One pull request, two commits:

1. Documents (this folder and the dated line in the layout plan).
2. The change: the move and the edits to the file, the allowlist, and the two
   fixture tests.

## Risks

- `SCRIPT_DIR` is derived from the new path; every path built from it must
  still resolve. The run to `211/211` shows it does.
- Skipped cases give no signal about the Ralph hooks. The `SKIP` line, which
  the runner repeats as `SKIPPED:`, keeps that visible.
- The file takes about 80 seconds, so the full suite is longer by that.

## Proof

- `sh tools/test/run.sh tests/smith-ctx-claude/scripts/inject-plan.sh`: ends
  with `Results: 211/211 passed, 0 failed`, one `SKIPPED:` line and `ALL
  PASS`. The same with `CLAUDE_JOB_DIR` set to any value.
- Before the change the file ended with `211/220 passed, 9 failed`, the
  failing lines being Tests 23 to 31 only.
- Mutation of another case (Test 8 expecting exit status 7): the runner
  prints `FAIL:` and `SOME FAILED`, and no `SKIPPED:` line.
- Mutations of Test 110 (a stand-in that takes nothing; the claim `mv` of
  `on-session-clear.sh` ignored): the test fails.
- Mutations of the fixtures (arm file not moved; `--bg` removed; `--enter`
  removed): the matching test fails.
- `sh tools/test/run.sh --all`: no failure.

## Definition of done

What the repository requires of every change: `smith-dev` quality gates,
`smith-preflight` GO, and a converged `smith-review` with its receipt.

# 2026-12-08: The Ralph cases are removed

## Files that change

- `tests/smith-ctx-claude/scripts/inject-plan.sh`: Tests 22 to 31, the helper
  `create_ralph_state`, the guard and `SKIP` line, their lines in the header
  list, `TOTAL` (212 to 211) and the `.ralph-resume-*` names in the
  `set_aside` calls.
- `docs/smith-ctx-claude/scripts/inject-plan.sh/adr/`: one ADR; the ADR it
  replaces is marked superseded.

## Risks

- Test 22 ran, so `TOTAL` drops by one, not by nine; the count check at the
  end of the file fails otherwise.
- The hook scripts have no Ralph function left to break: the callers of the
  removed constants are none (`git grep -n -E 'RALPH_STATE_FILENAME|ORCH_STATE_PREFIX'`).

## Proof

- `sh tools/test/run.sh tests/smith-ctx-claude/scripts/inject-plan.sh` ends
  with `Results: 211/211 passed, 0 failed` and `ALL PASS`, and prints no
  `SKIP Tests 23-31` line; before the change it ends with `212/212` and a
  `SKIPPED:` line.
- `git grep -n -i ralph -- tests/smith-ctx-claude/scripts/inject-plan.sh`
  prints nothing.

# 2026-12-08: A bare resume with several candidates is blocked

## Files that change

- `smith-ctx-claude/scripts/inject-plan.sh`: the block on an ambiguous bare
  resume, before the trigger checks.
- `smith-ctx-claude/scripts/lib-plan.sh`: the bare-resume test, the candidate
  list, the reason text, and the label cleaner moved from `on-session-clear.sh`.
- `smith-ctx-claude/scripts/on-session-clear.sh`: the paragraph for
  `PLAN_COUNT -ge 2` removed, and `_mr_clean` taken from `lib-plan.sh`.
- `tests/smith-ctx-claude/scripts/inject-plan.sh`: Tests 219 and 220 replaced
  and cases for BR-1 to BR-8 added.
- `smith-mode-plan-claude/references/HOOKS.md`: the rows of the two hooks.
- `docs/smith-ctx-claude/scripts/inject-plan.sh/adr/`: one ADR. The ADR in
  `docs/smith-ctx-claude/scripts/on-session-clear.sh/adr/` it replaces is
  marked superseded.

## Order of work

1. This section, the spec section, the intent section and the ADR.
2. The failing tests for BR-1 to BR-3, shown failing at `origin/main`, then the
   tests for BR-4 to BR-8.
3. The library functions and the block in `inject-plan.sh`.
4. The removal in `on-session-clear.sh` and the move of `_mr_clean`.
5. `HOOKS.md`.

## Risks

- A mid-session "continue" blocked by old flags. The restart marker limits the
  block to the first prompt after `/clear`.
- A flag and a plan of the same work counted twice. The flag holds no plan
  path, so this stays and the ADR says so.
- Moving `_mr_clean` changes a function the flag scan uses. The existing
  tests of the scan run whole.
- Where the restart marker is not installed, there is no block.

## Proof

- Before the change, the new BR-1 to BR-3 cases fail:
  `sh tools/test/run.sh tests/smith-ctx-claude/scripts/inject-plan.sh` shows
  `FAIL` for them.
- After it, the same command ends with `ALL PASS` and no `FAIL`.
- `git grep -n "only asks to resume" -- smith-ctx-claude` prints nothing.
- `sh tools/test/run.sh tests/smith-ctx-claude/scripts/on-session-clear.sh`
  does not exist as a file: the scan of that hook is tested in
  `tests/smith-ctx-claude/scripts/inject-plan.sh`, which runs whole.

## Definition of done

What the repository requires of every change: `smith-dev` quality gates,
`smith-preflight` GO, and a converged `smith-review` with its receipt.
