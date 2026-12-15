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

# 2026-12-08: A bare resume with several candidates is blocked

Authoritative code: `smith-ctx-claude/scripts/inject-plan.sh`,
`smith-ctx-claude/scripts/lib-plan.sh`,
`smith-ctx-claude/scripts/on-session-clear.sh`, and the flag writer
`smith-ctx-claude/scripts/write-reload-flag.sh` for the flag format. The hook
output contract is the section "UserPromptSubmit decision control" of
https://code.claude.com/docs/en/hooks (retrieved 2026-12-15).

Terms. A bare resume is a prompt that, with surrounding whitespace and
trailing `.`, `!`, `?` removed and lowercased, is `resume` or `continue`. A
candidate is a distinct non-empty label of a checkpoint flag still on disk
(fresh within 24 hours, same repository, not owned by another session) or a
distinct plan file that passes `classify_plan_scope` and was modified within
24 hours. The first prompt after `/clear` is the one that finds the
`.session-restart` marker with the source `clear`.

## BR-1 Two checkpoints block

When the first prompt after `/clear` is a bare resume, no valid
pending-reload flag exists and two distinct checkpoint labels are candidates,
the hook shall answer with `decision` `block` and a reason that lists both.

- Given two fresh same-repository flags with labels `auth-refactor` and
  `hook-docs`, and the restart marker `clear`
- When the prompt `continue.` is submitted
- Then the output is JSON with `"decision":"block"`, the reason holds both
  labels, and the output has no `additionalContext`.

## BR-2 Two plans block

When there is no flag and two fresh in-scope plans are candidates, the hook
shall block on a bare resume and list the plan file names.

- Given two plans modified within 24 hours and no flag
- When the prompt `resume` is submitted as the first prompt after `/clear`
- Then the output blocks and the reason holds both file names.

## BR-3 One of each blocks

When one checkpoint label and one other plan are candidates, the hook shall
block and list both.

- Given one fresh flag and one fresh plan
- When the prompt `Resume!` is submitted as the first prompt after `/clear`
- Then the output blocks and the reason holds the label and the file name.

## BR-4 The reason is one text with a usable example

The hook shall build the reason from one function in `lib-plan.sh`. The last
line shall be `Type which one, for example: resume «label»` when the first
candidate is a checkpoint, and `Type which one, for example: !load-plan
«file»` when it is a plan, and the last line shall read `(Nothing was sent to
the agent.)`. Control characters in a label are removed and a label is cut at
300 characters.

- Given a flag whose label holds a newline and an escape character
- When the hook blocks
- Then the reason holds the label on one line without the control characters.

## BR-5 A single candidate proceeds as before

When fewer than two candidates exist, the hook shall not block.

- Given one fresh plan and no flag, or two plans of which one is older than 24
  hours, or two flags with the same label, or a flag of another session or
  another repository
- When the prompt `resume` is submitted as the first prompt after `/clear`
- Then the output is the same as before this change and holds no `decision`.

## BR-6 A pending-reload flag proceeds as before

When a valid pending-reload flag exists, the hook shall load the flagged plan
and not block.

- Given a valid pending-reload flag and two fresh plans
- When the prompt `resume` is submitted as the first prompt after `/clear`
- Then the plan of the flag is loaded and the output holds no `decision`.

## BR-7 Anything else proceeds as before

When the prompt is not a bare resume, or is a bare resume that is not the
first prompt after `/clear`, the hook shall not block.

- Given two fresh plans
- When `resume the plan X`, `!load-plan X`, `reload`, an ordinary prompt, or
  `resume` with no restart marker is submitted
- Then the output holds no `decision`.

## BR-8 SessionStart no longer carries the ask paragraph

The `on-session-clear.sh` output shall not hold the paragraph that tells the
agent to use `AskUserQuestion` on a bare resume.

- Given two plans and no flag
- When `on-session-clear.sh` runs
- Then the output lists the plans and does not hold `only asks to resume`.
