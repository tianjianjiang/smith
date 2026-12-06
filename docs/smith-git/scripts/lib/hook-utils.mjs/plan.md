# Plan: hook input of the wrong shape is reported

> What and why: [intent.md](intent.md). Requirements: [spec.md](spec.md).

## Files that change

- `smith-git/scripts/lib/hook-utils.mjs`: the wrong-shape check.
- `smith-ctx-claude/scripts/askuserquestion-arity.mjs`: import the shared
  function in place of the private copy.
- `smith-git/scripts/tests/hook-utils.test.sh`: new test for HI-1 to HI-3.
- `smith-ctx-claude/scripts/tests/askuserquestion-arity.test.sh`: one case
  for HI-4.
- `smith-ctx-claude/scripts/tests/erase-guard.test.sh`: JSON `null` input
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

- `bash smith-git/scripts/tests/hook-utils.test.sh` ends with `PASS: hook-utils`;
  against `origin/main` it prints `FAIL:` for the wrong-shape case.
- `sh smith-ctx-claude/scripts/tests/askuserquestion-arity.test.sh` ends with
  `PASS: askuserquestion-arity`.
- `sh smith-ctx-claude/scripts/tests/gh-stack-guard.test.sh`,
  `sh smith-ctx-claude/scripts/tests/erase-guard.test.sh` and
  `bash smith-serena/scripts/tests/worktree-path-guard.test.sh` still pass.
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
