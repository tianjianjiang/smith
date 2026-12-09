# Plan: unreadable or wrong-shape hook input ends the hook with status 1

> What and why: [intent.md](intent.md). Requirements: [spec.md](spec.md).

## Files that change

- `smith-git/scripts/lib/hook-utils.mjs`: the wrong-shape check.
- `smith-ctx-claude/scripts/askuserquestion-arity.mjs`: import the shared
  function in place of the private copy.
- `tests/smith-git/scripts/lib/hook-utils.sh`: new test for HI-1 to HI-3.
- `tests/smith-ctx-claude/scripts/askuserquestion-arity.sh`: one case
  for HI-4.
- `tests/smith-ctx-claude/scripts/erase-guard.sh`: JSON `null` input
  moves from the silent cases to the reported ones (HI-1).
- `docs/smith-git/scripts/lib/hook-utils.mjs/`: these documents.

## Order of work

1. Documents (this folder).
2. Tests for HI-1 and HI-4, red against `origin/main`.
3. The check and the import, green.

## Risks

- A hook that relies on a non-object result: none found; every caller tests
  `!input` or reads a property that is absent on a non-object.
- Tests of other hooks assert the unreadable-input note: its text does not
  change. One test treated JSON `null` as silent; it now expects the note.

## Proof

- `bash tests/smith-git/scripts/lib/hook-utils.sh` ends with `PASS: hook-utils`;
  against `origin/main` it prints `FAIL:` for the wrong-shape case.
- `sh tests/smith-ctx-claude/scripts/askuserquestion-arity.sh` ends with
  `PASS: askuserquestion-arity`.
- `sh tests/smith-ctx-claude/scripts/gh-stack-guard.sh`,
  `sh tests/smith-ctx-claude/scripts/erase-guard.sh` and
  `bash tests/smith-serena/scripts/worktree-path-guard.sh` still pass.
- `grep -n "function readHookInput" -r smith-*/scripts` prints only
  `smith-git/scripts/lib/hook-utils.mjs`.

## Definition of done

Required of every change in this repository; each source holds the
checks, not this plan:

- `smith-dev/SKILL.md`: quality gates and the repository's test command pass.
- `smith-preflight/SKILL.md`: verdict GO.
- `smith-review/SKILL.md`: review converged, receipt written.
- `smith-secret-guard-local/SKILL.md`: scan of the diff, commit messages,
  branch name and pull request title is clean.

## Amendment of 2026-12-09: exit status 1

The first part of this plan is done at `origin/main`. This part covers
HI-1, HI-3 to HI-6 as changed or added.

### Files that change

- `smith-git/scripts/lib/hook-utils.mjs`: `readHookInput` ends the process
  with status 1 after the note.
- `smith-ctx-claude/scripts/attribution-guard.sh`: passes status 1 through
  when the module reports unreadable input.
- `smith-ctx-claude/references/HOOKS.md`: the sentence on malformed input of
  `exit-plan-mode-guard`.
- `tests/smith-git/scripts/lib/hook-utils.sh`: HI-1 and HI-3 expect status 1.
- The tests of the guards that read through `readHookInput` (every one of
  the 21 except `worktree-dirty-guard`, which has none): the case of
  malformed input expects status 1 and the note (HI-5); where a guard had no
  such case, one is added. `tests/smith-ctx-claude/scripts/attribution-guard.sh`
  adds HI-6.
- `docs/smith-git/scripts/lib/hook-utils.mjs/`: these documents and the ADR.

### Order of work

1. Documents (this folder), one commit.
2. Tests red against `origin/main`, then `readHookInput` and
   `attribution-guard.sh`, green, one commit.

### Risks

- A guard registered with `onFailure: "block"` would block on status 1; none
  is registered in this repository.
- A caller that read `null` for more than a silent allow: none; each of the
  21 callers returns without output on `null`.
- `attribution-guard.sh` cannot tell a failed import from an unreadable
  input by status alone; it reads the note on standard error.

### Proof

- `bash tests/smith-git/scripts/lib/hook-utils.sh` ends with
  `PASS: hook-utils`; against `origin/main` it prints `FAIL:` at HI-1.
- Each guard's test ends with its `PASS:` line.
- `git grep -n "hook input unreadable"` outside `docs/`, `tests/` and
  `hook-utils.mjs` prints only `attribution-guard.sh` and `HOOKS.md`.
- `sh tools/test/run.sh` ends with `EVERY TEST PASSES WITH ITS DEPENDENCIES
  ALONE`.

### Definition of done

Unchanged: the list above.
