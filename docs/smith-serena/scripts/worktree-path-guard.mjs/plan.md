# Plan: worktree-path-guard and worktrees that are gone

Source: `intent.md` and `spec.md` in this folder.

## Files that change

- `smith-serena/scripts/worktree-path-guard.mjs`
- `smith-serena/scripts/tests/worktree-path-guard.test.sh`
- this folder

## Order of work

1. Documents (this folder), one commit.
2. Test made strict (`expect_built_in_only`), seen failing; then the code.

## Risks

- A path under `.claude/worktrees/` that names a live worktree is handled
  earlier (it matches a live checkout), so it is not affected.

## Proof

- `bash smith-serena/scripts/tests/worktree-path-guard.test.sh`: every line
  `PASS`, none `FAIL`.
- `bash smith-serena/scripts/tests/run-all.sh`: ends without a failure.

## Definition of done

What the repository requires of every change: `smith-dev` quality gates,
`smith-preflight` GO, and a converged `smith-review` with its receipt.
