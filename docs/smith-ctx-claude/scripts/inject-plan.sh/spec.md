# Spec: plan-injection test and Stop hook fixtures under the runner

Authoritative code: `tests/smith-ctx-claude/scripts/inject-plan.sh`,
`tools/test/run.sh`, `smith-ctx-claude/scripts/enforce-clear.sh`,
`smith-ctx-claude/scripts/on-session-clear.sh`, and the fixtures
`evals/smith-ctx-claude/references/auto-context-reset/dispatch-background-session-on-stop.sh`
and `orca-stop-hook-clear.sh`.

## IP-1 The runner runs the file

The repository shall keep the plan-injection test at
`tests/smith-ctx-claude/scripts/inject-plan.sh`, where `tools/test/run.sh
--list` lists it.

- Given the default branch
- When `sh tools/test/run.sh --list` runs
- Then the output holds `tests/smith-ctx-claude/scripts/inject-plan.sh`, and
  `smith-ctx-claude/scripts/test-inject-plan.sh` does not exist.

## IP-2 Deferred Ralph cases are skipped, and said so

While the Ralph hooks are not restored, the test shall not run Tests 23 to 31,
shall print one line that starts with `SKIP` and names them, and shall leave
them out of its total.

- Given the file with its guard in place
- When `sh tools/test/run.sh tests/smith-ctx-claude/scripts/inject-plan.sh`
  runs
- Then the output holds `SKIP Tests 23-31`, `Results: 211/211 passed, 0
  failed`, a `SKIPPED:` line for the file, and `ALL PASS`.

A failing case among the others still fails the run:

- Given the same file with the expectation of Test 8 broken
- When the runner runs it
- Then the output holds `FAIL:` for the file and `SOME FAILED`, and no
  `SKIPPED:` line.

## IP-3 Test 8 does not depend on the host

When the test runs, it shall run with no `CLAUDE_JOB_DIR`, because
`enforce-clear.sh` prints a `SMITH_CTX_NO_CHECKPOINT` system message on a
continuing stop when it is set, and Test 8 expects no output there.

- Given a host with `CLAUDE_JOB_DIR` set
- When the test runs
- Then Test 8 passes and the results line is `211/211 passed`.

## IP-4 Test 110 shows the lost sweep

Test 110 shall pass only when the flag has left the flags folder because
another process took it, the same sweep with no such process reports `1
removed as older than 7 days`, and the run with it reports no removal.

- Given a seven-day-old flag and a stand-in `mv` that takes the flag and
  fails
- When `on-session-clear.sh` runs
- Then the flag is gone, and the output does not hold `removed as older
  than 7 days`.

Mutations that Test 110 must fail: a stand-in that no longer takes the flag;
`on-session-clear.sh` counting a sweep after its claim `mv` failed.

## IP-5 The background dispatch fixture

The fixture `dispatch-background-session-on-stop.sh` shall, when its arm file
exists, move the arm file away and run `claude --bg --model «model»
--add-dir «folder» -- «prompt»` once, recording the variables and the output
in `«arm file».sent`; when it is not armed it shall run nothing.

- Given an arm file, a stand-in `claude` first on `PATH`, and a prompt file
- When the fixture runs, and runs again
- Then `claude` got `--bg`, the model, the folder and the prompt once, the
  arm file is gone, and the second run calls nothing.

Mutations the test must fail: the move of the arm file removed; `--bg`
removed.

## IP-6 The Orca clear fixture

The fixture `orca-stop-hook-clear.sh` shall, when its arm file exists, move
the arm file away and run `«orca» terminal send --terminal «terminal» --text
/clear --enter --json` once, recording the output in `«arm file».sent`; when
it is not armed it shall run nothing.

- Given an arm file, a stand-in for the command named by
  `ORCA_CLI_COMMAND`, and a terminal name
- When the fixture runs, and runs again
- Then the stand-in got exactly that command once, the arm file is gone, and
  the second run calls nothing.

Mutations the test must fail: the move of the arm file removed; `--enter`
removed.

# 2026-12-08: The Ralph cases are removed

## IP-7 The file holds no case about Ralph

The test shall hold no case, helper, guard or `SKIP` line about Ralph, and
shall print no `SKIP Tests 23-31` line. This replaces IP-2.

- Given the test file after the change
- When `sh tools/test/run.sh tests/smith-ctx-claude/scripts/inject-plan.sh`
  runs
- Then `git grep -n -i ralph` on the file prints nothing, the output holds
  `Results: 211/211 passed, 0 failed` and `ALL PASS`, and no
  `SKIP Tests 23-31` line.

A failing case still fails the run:

- Given the same file with the expectation of Test 8 broken
- When the runner runs it
- Then the output holds `FAIL:` for the file and `SOME FAILED`.

IP-3 reads `211/211` as before: the count of cases that run is 211 after
this change, one fewer than the 212 that ran before it (Test 22 is removed
with the others).
