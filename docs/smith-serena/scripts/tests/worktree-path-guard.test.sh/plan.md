# Plan: fixtures and block reasons of worktree-path-guard.test.sh

Source: `intent.md` and `spec.md` in this folder.

## Files that change

- `tests/smith-serena/scripts/worktree-path-guard.sh`
- this folder

## Order of work

1. Documents (this folder), one commit.
2. Fixture root and the `mv` step stop the test on failure; the four cases
   assert their block reason; one commit. Edits are local lines, so they
   rebase over other changes to the file.

## Risks

- An asserted reason that is wrong makes a healthy case fail; each reason was
  taken from the output of the hook for that input, and the full test is run.

## Proof

- `mktemp` stub exits 1: `FAIL: fixture root: mktemp failed`, exit 1. At
  `origin/main` the same stub gives `FAIL: fixture commit in /repo-a`: the
  fixtures are built at the top of the filesystem.
- `mv` stub exits 1: `FAIL: fixture: worktree directory could not be moved away`.
- `bash tests/smith-serena/scripts/worktree-path-guard.sh`: no `FAIL`
  line; it takes several minutes.
- `sh tools/test/run.sh --all`: ends without a failure.

## Definition of done

What the repository requires of every change: `smith-dev` quality gates,
`smith-preflight` GO, and a converged `smith-review` with its receipt.
