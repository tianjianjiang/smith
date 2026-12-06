# Intent: cleanup restores tracked files to HEAD

Status: proposed on 2026-12-06.

## Problem

`smith-worktree/SKILL.md` "Sync-After-Squash-Merge" tells the reader, after
a change was mirrored back into the primary checkout and then squash-merged,
to run `git checkout -- «tracked-files-from-the-PR»`. That command takes the
index as its source, not `HEAD`. A mirrored edit that was also staged stays
staged and stays in the work tree, so the primary checkout keeps the stale
copy and `git pull --ff-only` can refuse or leave it behind.

## Proposed outcome

- After the cleanup step, the index and the work tree of every listed
  tracked file equal `HEAD`.
- The step still runs only after the user's yes to both cleanup steps, with
  the result of `git status --porcelain` shown first.

## Affected users and systems

Users who evaluate a change in the primary checkout before it merges;
`smith-worktree/SKILL.md`.

## Constraints

- Wording stays within the existing section; no new skill, script or file.
- The yes-gate does not change: `git status --porcelain` is shown first, and
  the block runs only after the user's yes to both steps.
- The `/usr/bin/trash` step takes the new untracked folders and also the
  tracked files the PR added, which are unstaged first and never restored
  from `HEAD`.

## Open questions

None.

## Out of scope

- The other lines of the cleanup section (`ExitWorktree`, fetch and prune,
  branch removal).
