# Plan: cleanup restores tracked files to HEAD

> What and why: [intent.md](intent.md). Requirements: [spec.md](spec.md).

## Files that change

- `smith-worktree/SKILL.md`: the cleanup commands and the sentences about them.
- `docs/smith-worktree/`: these documents.

No decision of this change outlives it, so there is no `adr/` folder.

## Order of work

1. Documents (this folder), one commit.
2. The `SKILL.md` change, one commit.

## Risks

- A host with Git older than 2.23 lacks `git restore`; the repository
  already relies on newer Git (`git worktree`, `gh stack`).

## Proof

- `grep -c "git checkout --" smith-worktree/SKILL.md` prints `0`; at
  `origin/main` it prints `2` (WT-1).
- `grep -n "git restore --source=HEAD --staged --worktree --" smith-worktree/SKILL.md`
  prints one line (WT-1).
- `grep -n "only after the user's yes to both steps" smith-worktree/SKILL.md`
  prints one line (WT-2).
- In a scratch repository made with `mktemp -d` (init, one commit, then
  `echo a > new.txt; git add new.txt`): `git ls-tree --name-only HEAD -- new.txt`
  prints nothing; `git restore --staged -- new.txt` then leaves `new.txt` on
  disk and `git status --porcelain` prints `?? new.txt`; moving it to the
  Trash leaves the repository clean. Restoring it with
  `--source=HEAD --staged --worktree` instead erases it, which is why the
  block sorts paths first (WT-3). A file in `HEAD` edited and staged ends
  with an empty `git status --porcelain` after the restore line (WT-1).

## Definition of done

Required of every change in this repository; each source holds the
checks, not this plan:

- `smith-dev/SKILL.md`: quality gates and the repository's test command pass.
- `smith-preflight/SKILL.md`: verdict GO.
- `smith-review/SKILL.md`: review converged, receipt written.
- `smith-secret-guard-local/SKILL.md`: scan of the diff, commit messages,
  branch name and pull request title is clean.
