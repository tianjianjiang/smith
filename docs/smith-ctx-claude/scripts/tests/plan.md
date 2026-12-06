# Plan: tests of smith-ctx-claude that pass on the wrong state

Implements `spec.md`. Where this plan and `spec.md` disagree, `spec.md` wins
and this file is corrected in the same commit.

## Files that change

- `smith-ctx-claude/scripts/tests/checkout-provenance.test.sh`,
  `context-warning.test.sh`, `on-session-compact.test.sh`: the `mktemp -d`
  check; the positive check of the fable case.
- `smith-ctx-claude/scripts/tests/spawn-ledger-report.test.sh`: the detached
  HEAD case.
- `smith-ctx-claude/scripts/tests/subagent-contract-guard.test.sh`: the
  absent-config case.
- `smith-ctx-claude/scripts/tests/run-affected.test.sh`: `quiet_git`, a case
  for it, four status checks.
- `smith-ctx-claude/scripts/tests/run.sh` and `run.test.sh`: the `SKIPPED:`
  line.
- This folder.

## Order of work

1. Documents (this folder), one commit.
2. For `run.sh` and `quiet_git`, the failing case first, then the change.
3. The other strengthened cases, each shown to fail on the wrong state.
4. `sh smith-ctx-claude/scripts/tests/run.sh --all`.

## Risks

- `run-affected.test.sh` runs under `sh`, where a variable set in front of a
  function call stays set afterwards; the git-variable case sets them in a
  subshell.
- A line that starts with `SKIP` in a test's output now adds a `SKIPPED:` line
  to the output of `run.sh`; nothing parses that output.

## Proof

- With a `mktemp` that exits 1 first on `PATH`, the three tests print
  `FAIL: mktemp could not create a fixture folder`.
- With a hook that prints nothing for the fable transcript, `context-warning.test.sh`
  fails at the fable case.
- `sh smith-ctx-claude/scripts/tests/run-affected.test.sh` prints
  `PASS: run-affected`, and fails at the git-variable case when `quiet_git`
  does not unset the variables.
- `sh smith-ctx-claude/scripts/tests/run.test.sh` prints `PASS: run`; before the
  change it fails at the skipped-test case.
- `sh smith-ctx-claude/scripts/tests/run.sh --all` prints `ALL PASS`.

## Definition of done

What `smith-dev` "Pre-PR Quality Gates" and "Before You Finish", `smith-preflight`
and `smith-review` already require of every change: the tests pass, the
secret scan is clean, `/smith-review` has converged, and `/smith-preflight`
reports `GO`.

## Section of 2026-12-06: no lint for `rm` in skill text

Implements `§skill-text-rm-denied-at-run-time` of `spec.md`.

### Files that change

- `adr/2026-12-06-no-rm-text-lint.md`, and `intent.md`, `spec.md` and this
  file in this folder. No code changes.

### Order of work

1. Documents, one commit.

### Risks

- A skill that tells an agent to run `rm` stays unflagged until the call
  runs; `erase-guard.mjs` denies it there.

### Proof

- `sh smith-ctx-claude/scripts/tests/erase-guard.test.sh` prints
  `PASS: erase-guard`.
- `git grep -nE '(^|[[:space:]`])rm[[:space:]]+-?[A-Za-z]' -- '*.md'` lists
  the HOOKS.md probe among prose lines.

Definition of done: the section above of this file holds it.
