# Plan: worktree-path-guard and worktrees that are gone

Source: `intent.md` and `spec.md` in this folder.

## Files that change

- `smith-serena/scripts/worktree-path-guard.mjs`
- `tests/smith-serena/scripts/worktree-path-guard.sh`
- this folder

## Order of work

1. Documents (this folder), one commit.
2. Test made strict (`expect_built_in_only`), seen failing; then the code.

## Risks

- A path under `.claude/worktrees/` that names a live worktree is handled
  earlier (it matches a live checkout), so it is not affected.

## Proof

- `bash tests/smith-serena/scripts/worktree-path-guard.sh`: every line
  `PASS`, none `FAIL`.
- `sh tools/test/run.sh --all`: ends without a failure.

## Definition of done

What the repository requires of every change: `smith-dev` quality gates,
`smith-preflight` GO, and a converged `smith-review` with its receipt.

## Edge whitespace, planned 2026-12-10

### Files that change

- `smith-serena/scripts/worktree-path-guard.mjs`
- `smith-serena/references/HOOKS.md`
- `tests/smith-serena/scripts/worktree-path-guard.sh`
- this folder

### Order of work

1. The test cases of WG-3 replace the case that judged an untrimmed path; run
   them against the old code and see `FAIL: prefixed path with a leading space`.
2. The guard blocks a path with edge whitespace that it would act on; the
   reference page gains the row.

### Risks

- A caller that sends edge whitespace on a path inside Serena's root gets one
  extra round trip; the message says what to change.

### Proof

- `bash tests/smith-serena/scripts/worktree-path-guard.sh`: every line `PASS`,
  none `FAIL`; before the change the first WG-3 case failed.

### Definition of done

What the repository requires of every change: the quality gates of
`smith-dev`, a `smith-preflight` GO, and a converged `smith-review` with its
receipt.
