# Plan: fixtures of link-worktree-memories.test.sh

Source: `intent.md` and `spec.md` in this folder.

## Files that change

- `smith-serena/scripts/tests/link-worktree-memories.test.sh`
- this folder

## Order of work

1. Documents (this folder), one commit.
2. Make the fixture root, `new_worktree` and the two `mv` steps stop the test
   on failure, one commit.

## Risks

- A caller of `new_worktree` that relied on its silent success: none; every
  caller now ends in `|| fail "fixture worktree «name»"`.

## Proof

Stubs go in a folder at the front of `PATH`; the test is run from a scratch
folder.

- `mktemp` stub exits 1: output `FAIL: fixture root: mktemp failed`, exit 1.
  At `origin/main` the same stub leaves `$TMP` empty and the test builds
  fixtures at `/repo-a`.
- `git` stub that fails `worktree add`: the message of the stub and
  `FAIL: fixture worktree missing`, exit 1.
- `mv` stub exits 1: `FAIL: fixture: repo-b .serena could not be moved away`.
- `bash smith-serena/scripts/tests/link-worktree-memories.test.sh`: every
  line `PASS`, ends `ALL PASS: link-worktree-memories`.
- `bash smith-serena/scripts/tests/run-all.sh`: ends without a failure.

## Definition of done

What the repository requires of every change: `smith-dev` quality gates,
`smith-preflight` GO, and a converged `smith-review` with its receipt.
