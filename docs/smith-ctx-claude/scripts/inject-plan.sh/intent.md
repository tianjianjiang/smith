# Intent: run the plan-injection tests and the Stop hook fixtures in the runner

## Problem

`smith-ctx-claude/scripts/test-inject-plan.sh` is the largest test of the
context hooks (`inject-plan.sh`, `enforce-clear.sh`, `on-session-clear.sh`).
It sits outside any tests folder, and no runner runs it, so a change that
breaks it is found only by a reader who remembers it. On `origin/main` it
ends with `Results: 211/220 passed, 9 failed`; the nine failures are Tests 23
to 31, which check Ralph behaviour whose production functions were removed in
commit `f6fd825`. Putting the file under the runner as it is would turn CI red
on every pull request.

Three smaller defects sit with it:

- Test 8 passes only when the host sets no `CLAUDE_JOB_DIR`. With it set,
  `enforce-clear.sh` prints a `SMITH_CTX_NO_CHECKPOINT` message on a
  continuing stop, and the test, which expects no output, fails (210/220).
- Test 110 asserts only that the text `removed as older than 7 days` is
  absent. It passes as well when the flag was never swept, so it does not
  show that a sweep lost to a concurrent hook is left uncounted.
- The two fixtures `evals/smith-ctx-claude/references/auto-context-reset/dispatch-background-session-on-stop.sh`
  and `orca-stop-hook-clear.sh` have no test; only the live evaluations run
  them.

## Proposed outcome

- The plan-injection test runs in `tools/test/run.sh`, at the mirrored path
  of the first script it names, and ends green.
- Tests 23 to 31 are kept unchanged, do not run, and the run says so in one
  line.
- Test 8 gives the same result on every host.
- Test 110 fails when no sweep was lost to a concurrent hook, and when the
  sweep reports a removal it did not perform.
- Each Stop hook fixture has a test that fails when the fixture stops
  consuming its arm file or sends the wrong command.

## Affected users and systems

Maintainers who run `tools/test/run.sh`; CI; `erasing-calls.allowlist`, whose
entries name the file by path.

## Constraints

- No case of Tests 23 to 31 is deleted or rewritten.
- `enforce-clear.sh` and the other scripts under test are not changed.
- No new environment variable.
- Tests do not use the real `claude` or `orca` commands.

## Open questions

- Whether the Ralph guarantees of Tests 23 to 31 come back (for example, that
  the Stop hook does not block while a Ralph loop runs) is a product
  decision that no record settles. Until it is taken, the cases stay guarded.

## Out of scope

- Splitting the file into one test per script
  (`adr/2026-12-07-test-at-first-subject.md`).
- Restoring or removing the Ralph hooks.
- The live evaluations that use the fixtures, and the move of the fixtures.
- Test 8 as a failure of the hook: with `CLAUDE_JOB_DIR` set, the message of
  `enforce-clear.sh` is the intended behaviour of a background session; the
  test is what depended on the host.

# 2026-12-08: The Ralph cases are removed

## Problem

Tests 22 to 31 build a Ralph state file. Nine of them sit behind a guard
because the hook code they check was removed, and the first section of this
file kept them for a restore. Ralph is deprecated and `smith-ralph` is
retired (`docs/.deprecated/`), so the restore will not come.

## Proposed outcome

The file holds no case, helper, guard or `SKIP` line about Ralph, and still
ends green.

## Open questions

- None. The open question of the first section, whether the Ralph guarantees
  come back, is answered: they do not.

## Out of scope

- Any other case of the file.

# 2026-12-08: A bare resume with several candidates is blocked

## Problem

After `/clear`, a first message of only "resume" or "continue" leaves the
agent with nothing to say which work to restore. When several checkpoints or
plans could be meant, the agent has picked one. In three of 172 recorded bare
resumes the pick was wrong and drew a complaint. One of them is the case that
the `on-session-clear.sh` paragraph for a bare resume (#428) targets: no
reload flag existed, and the agent took a label from a `CLAUDE.md` of the
worktree. That paragraph is only a sentence for the agent to follow, and the
agent can ignore it. The `SessionStart` hook also cannot read the first
message, so it cannot tell a bare resume from any other opening.

## Proposed outcome

When the first message after `/clear` is a bare resume and two or more
distinct candidates exist, the `UserPromptSubmit` hook `inject-plan.sh` blocks
the message and shows the user the candidates by name, so the user types which
one. Nothing reaches the agent for that message. In every other case the hook
behaves as before. The paragraph in `on-session-clear.sh` is removed.

## Affected users and systems

- Users who open a session with "resume" or "continue" after `/clear`.
- `smith-ctx-claude/scripts/inject-plan.sh`, `lib-plan.sh` and
  `on-session-clear.sh`, their tests, and the hook table in
  `smith-mode-plan-claude/references/HOOKS.md`.
- Claude Code only. The smith hooks do not run in pi.

## Constraints

- A block shows the user a reason and adds nothing to the agent's context.
- Candidates are counted by distinct name, not by the five entries that
  `on-session-clear.sh` lists, because that list always has five.
- A checkpoint flag records a free-text label and no plan path, so a flag and
  a plan are counted separately even when they are the same work.
- The `smith-guidance` rule to ask instead of assuming stays.
- No change to hook registration.

## Open questions

- None. The wording of the block reason is for the owner to approve before
  the push.

## Out of scope

- A bare resume in the middle of a session, or with no restart marker.
- Checkpoint flags that `SessionStart` already consumed: it asks for two or
  more of them itself.
- Choosing among candidates for the user, and any change to the tool that
  writes checkpoints.
