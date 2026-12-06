# Plan: register the compact-time checkpoint reminder

Implements `spec.md`. Where this plan and `spec.md` disagree, `spec.md` wins and
this file is corrected in the same commit.

## Files that change

- `smith-mode-plan-claude/references/HOOKS.md`: a row in the hook table, the
  command under the `compact` matcher, and the install-note list of scripts.
- `smith-ctx-claude/scripts/tests/hooks-registration.test.sh` (new).
- This folder.

## Order of work

1. Documents (this folder), one commit.
2. The test; it fails against the unchanged `HOOKS.md`.
3. The `HOOKS.md` edit; the test passes.

## Risks

- A reader who registered only `mark-session-restart.sh` under `compact` now has
  a reminder repeated at every compaction while a flag stays unconsumed. The
  hook header and `HOOKS.md` already state that this is accepted.

## Proof

- `sh smith-ctx-claude/scripts/tests/run.sh smith-ctx-claude/scripts/tests/hooks-registration.test.sh`
  prints a `PASS` line per requirement and exits 0; before the `HOOKS.md` edit
  it fails at `block-registers-compact-reminder`.
- `sh smith-ctx-claude/scripts/tests/run.sh smith-ctx-claude/scripts/tests/on-session-compact.test.sh`
  exits 0.

## Definition of done

What `smith-dev` "Pre-PR Quality Gates" and "Before You Finish", `smith-preflight`
and `smith-review` already require of every change: the tests pass, the secret
scan is clean, `/smith-review` has converged, and `/smith-preflight` reports `GO`.
