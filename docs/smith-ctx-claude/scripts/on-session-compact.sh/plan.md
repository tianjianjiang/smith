# Plan: register the compact-time checkpoint reminder

Implements `spec.md`. Where this plan and `spec.md` disagree, `spec.md` wins and
this file is corrected in the same commit.

## Files that change

- `smith-mode-plan-claude/references/HOOKS.md`: a row in the hook table, the
  command under the `compact` matcher, and the install-note list of scripts.
- the test of the registration (new; replaced by Proof commands on 2026-12-16).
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

- the test of the registration printed a `PASS` line per requirement; before
  the `HOOKS.md` edit it failed at `block-registers-compact-reminder`. Its
  checks are the Proof of 2026-12-16.
- `sh tools/test/run.sh tests/smith-ctx-claude/scripts/on-session-compact.sh`
  exits 0.

## Definition of done

What `smith-dev` "Pre-PR Quality Gates" and "Before You Finish", `smith-preflight`
and `smith-review` already require of every change: the tests pass, the secret
scan is clean, `/smith-review` has converged, and `/smith-preflight` reports `GO`.

## 2026-12-16: the registration test becomes Proof commands

The test searched one document, `smith-mode-plan-claude/references/HOOKS.md`,
for the registration of `on-session-compact.sh`. A search of a document is not
kept as a test, so the two scenarios of `spec.md` are the commands below.
No other test reads that document for this hook.

### Files that change

- the test `hooks-registration`, in `smith-ctx-claude/scripts/tests/`: erased by `git rm` in the
  reviewable diff.
- This folder.

### Risks

- A restructured `HOOKS.md` makes a command print `0` although the hook is
  still registered; the commands then change in the same commit.

### Proof

Run in the repository root; `H` is `smith-mode-plan-claude/references/HOOKS.md`.

1. `awk '/"matcher": "compact"/ { on = 1 } on { print } on && /^      }/ { exit }' $H | grep -c 'smith-ctx-claude/scripts/on-session-compact\.sh"'`
   prints `1` (§block-registers-compact-reminder).
2. `` git grep -c -E '^\| `on-session-compact\.sh` \| SessionStart \(`compact`\)' -- $H ``
   prints `$H:1`, and
   `sed -n '/^## Installation/,/^### 2\./p' $H | grep -c 'on-session-compact\.sh'`
   prints `1` (§table-lists-compact-reminder).

### Definition of done

What the repository requires of every change: the quality gates of
`smith-dev`, a `smith-preflight` GO, and a converged `smith-review` with its
receipt.
