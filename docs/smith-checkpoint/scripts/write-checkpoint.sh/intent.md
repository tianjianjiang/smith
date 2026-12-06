# Intent: write-checkpoint.sh says what it did with a worktree memory

## Problem

`smith-checkpoint/scripts/write-checkpoint.sh` no longer erases anything: it
moves a file into a folder made by `mktemp -d`. Its messages still speak of
erasing. Relocation reports `Removed duplicate worktree memory`, and the Reload
block and an error line count `removed`; the backup warning says it could not
`prune` a backup. A person who reads them is told a file is gone when it was
moved.

When `mktemp -d` fails, the move of an identical worktree memory fails too.
The script runs under `set -e`, so it stops there with only the message of
`mktemp` itself, in the middle of the relocation and before any backend is
written. Nothing says which file was being moved, or that no backend was
written.

## Proposed outcome

- The messages say moved aside, not removed, and the backup warning says it
  could not move the old backup aside.
- When an identical worktree memory cannot be moved aside, the script prints an
  error that names the file and the counts so far, says no backend was written,
  and exits 1, as the neighbouring error for a failed comparison does.

## Affected users and systems

Anyone who reads the stderr lines or the Reload block of a checkpoint, and the
`/clear` restore that follows it. The Reload block wording is described in
`smith-checkpoint/references/checkpoint-state-integrity/spec.md`.

## Constraints

- The failure still stops the run before a backend is written; only the message
  changes. A move is still never replaced by an erasing call.
- No new file, flag or setting.

## Open questions

- None.

## Out of scope

- The behaviour of the hooks that share the move-aside helper; see
  `docs/smith-ctx-claude/scripts/lib-context.sh/intent.md`.
- The internal counter name `RELOCATED_REMOVED`; it is not shown to anyone.
