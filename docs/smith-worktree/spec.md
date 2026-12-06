# Spec: cleanup restores tracked files to HEAD

## Requirements

### WT-1

The cleanup block of `smith-worktree/SKILL.md` "Sync-After-Squash-Merge"
shall restore the listed tracked files from `HEAD` into both the index and
the work tree.

- Given the cleanup block of `smith-worktree/SKILL.md`
- When its tracked-file command is read
- Then it is `git restore --source=HEAD --staged --worktree --` followed by
  the file list, and the text does not contain `git checkout --`.

### WT-2

The cleanup block shall run only after the user's yes to both cleanup steps,
given after `git status --porcelain` was shown.

- Given the paragraph before the cleanup block
- When it is read
- Then it tells the reader to run `git status --porcelain`, show its result,
  and run the block only after the user's yes to both steps.

### WT-3

If a tracked path of the PR is not in `HEAD`, then the cleanup block shall
unstage it and move it to the Trash, and shall not restore it from `HEAD`.

- Given a file staged as new in the primary checkout, absent from `HEAD`
- When the cleanup block is carried out for it
- Then `git ls-tree --name-only HEAD -- «path»` prints nothing, the file is
  unstaged, it is moved to the Trash, and it is not erased.

WT-1 and WT-2 are text requirements, checked by the `grep` commands under
Proof in [plan.md](plan.md); WT-3 is carried out there in a scratch
repository.
