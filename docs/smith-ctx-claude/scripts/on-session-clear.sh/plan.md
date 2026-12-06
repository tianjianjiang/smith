# Plan: the flag-removal hint of the session-clear hook

> What is asked for, in `intent.md`; what must hold, in `spec.md`; the
> decision, in `adr/2026-12-06-trash-hint-fallback.md`.

## Files that change

- `smith-ctx-claude/scripts/on-session-clear.sh`: the hint, in the notes
  block after the "same repository, selectable" rows, and the comment at
  the flag-key allowlist that names the command.
- `smith-ctx-claude/scripts/test-inject-plan.sh`: Test 70 pins the probe
  to a present program; new Tests 70b and 70c; the `TOTAL` count.
- `docs/smith-ctx-claude/scripts/on-session-clear.sh/`: these documents.

## Order of work

1. Commit these documents.
2. Add Tests 70b and 70c and run them; both fail on the current hook.
3. Change the hook until Tests 70, 70b and 70c pass.
4. Run the whole test file and the repository's test runner.
5. Ship with `/smith-ship`.

## Risks

- The hint grows a branch; a later edit of one wording can leave the other
  two stale. Each form has its own test.
- `SMITH_TRASH_PROBE` is read by the hook in production. Unset, it has no
  effect.

## Proof

- `bash smith-ctx-claude/scripts/test-inject-plan.sh`: Tests 70, 70b and
  70c pass; before the change 70b and 70c fail.
- `sh smith-ctx-claude/scripts/tests/run.sh --all`: prints `ALL PASS`.
- `grep -n 'usr/bin/trash' smith-ctx-claude/scripts/on-session-clear.sh`:
  the command is built only inside the branch that probes the program.

## Definition of done

What the repository requires of every change:

- Formatters, linters and tests pass (`smith-dev/SKILL.md`, "Code Quality").
- `/smith-preflight` gives GO (`smith-preflight/SKILL.md`).
- `/smith-review` reports converged and its receipt is recorded
  (`smith-review/SKILL.md`, steps 5 and 6).
- Commit messages, branch name and pull request body follow
  `smith-style/SKILL.md` and `smith-gh-pr/SKILL.md`.
- This plan matches what was built.

## 2026-12-06: a bare resume with several candidates

Decision: `adr/2026-12-06-bare-resume-ask.md`. Requirements: `spec.md`,
§bare-resume-ask, §bare-resume-headless, §bare-resume-single.

### Files that change

- `smith-ctx-claude/scripts/on-session-clear.sh`: the "Recent plans"
  block of the no-plan path.
- `smith-ctx-claude/scripts/test-inject-plan.sh`: Tests 219 and 220; the
  `TOTAL` count; Test 71 sets the plans aside, since two listed plans now
  make the hook ask.
- These documents.

### Order of work

1. Commit these documents.
2. Add Tests 219 and 220; 219 fails on the current hook.
3. Add the rule to the hook until both pass.
4. Run the whole test file and the repository's test runner.
5. Ship with `/smith-ship`.

### Risks

- The rule is text; an agent can ignore it. The test pins that the text
  is present, not that it is obeyed.
- Output grows by one paragraph on each `/clear` with two or more plans.

### Proof

- `bash smith-ctx-claude/scripts/test-inject-plan.sh`: Tests 219 and 220
  pass; before the change 219 fails.
- `sh smith-ctx-claude/scripts/tests/run.sh --all`: prints `ALL PASS`.

## 2026-12-06: the report names files that were renamed, not moved

Implements `§set-aside-reported`.

### Files that change

- `smith-ctx-claude/scripts/on-session-clear.sh`: one sentence each in the
  fallback line, the block tail and the notes, shown when `SET_ASIDE_COUNT`
  is above zero.
- `smith-ctx-claude/scripts/tests/on-session-clear-set-aside.test.sh` (new).
- These documents.

### Order of work

1. Documents, one commit.
2. The failing test, then the sentences; the test passes.

### Risks

- The three places repeat one fact in three wordings, as the existing counters
  do; a fourth report path would need its own sentence.

### Proof

- `bash smith-ctx-claude/scripts/tests/on-session-clear-set-aside.test.sh`
  fails at the missing sentence before the change and prints
  `PASS: on-session-clear-set-aside` after it.
- `sh smith-ctx-claude/scripts/tests/run.sh --all` prints `ALL PASS`.
