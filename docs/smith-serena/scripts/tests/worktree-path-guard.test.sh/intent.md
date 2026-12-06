# Intent: fixtures and block reasons of worktree-path-guard.test.sh

## Problem

`smith-serena/scripts/tests/worktree-path-guard.test.sh` has two weak spots:

- The fixture root is made with `TMP=$(cd "$(mktemp -d)" && pwd -P)`. When
  `mktemp` fails, `$TMP` is empty and the fixture repositories are made at
  `/repo-a`, at the top of the filesystem, instead of in a temporary folder.
- Several cases assert that the hook blocks (exit 2) but not why, so the hook
  could block for another reason and the case would still pass: the two
  `replace_in_files` calls without a usable path and the path into a
  worktree outside Serena's root (which only checked that a wrong suggestion
  is absent). The step that moves the `gone`
  worktree away is not checked either.

## Proposed outcome

The test stops with a `FAIL:` line when the fixture root cannot be made or
entered, or when the `gone` worktree cannot be moved away. Each of the cases
above asserts the reason the hook gives.

## Affected users and systems

Whoever runs `smith-serena/scripts/tests/worktree-path-guard.test.sh`, and
`smith-serena/scripts/tests/run-all.sh` that calls it. The hook
`smith-serena/scripts/worktree-path-guard.mjs` is not changed.

## Constraints

Test-only change. The test file was last changed by a merged pull request, so
the edits stay small and local.

## Open questions

None.

## Out of scope

- `new_worktree` of this file: it already checks `git worktree add` and every
  caller ends in `|| fail`; nothing is left to build.
- The corrected path the guard names for a path with a leading space repeats
  the prefix (`.claude/worktrees/one/ .claude/worktrees/one/src/alpha.md`);
  that is a change to the hook, and this change is test-only. The test keeps
  its block check for that case and pins no suggestion.
- `smith-serena/scripts/tests/uv-tool-health-check.test.sh` makes its root
  with an unchecked `TMP=$(mktemp -d)`; it is another test file.
