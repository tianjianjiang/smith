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

## 2026-12-17: a retried checkpoint writes no second entry

### Problem

`write-checkpoint.sh` writes Serena first and Basic-Memory second. When
Basic-Memory fails, it rolls Serena back, so an ordinary failure leaves no
duplicate. Two cases are not covered: the run dies between the two writes
(kill, timeout, lost network), and a restore itself fails. In both, Serena
holds the new entry and Basic-Memory does not. A rerun makes a new
timestamp, so Serena gets a second, near-identical entry and Basic-Memory
gets one. Nothing tells the rerun that the first attempt already wrote.

### Proposed outcome

- A rerun of the same checkpoint names the entry heading of the first run.
  A backend whose newest entry carries that heading is not written again.
- After the rerun each backend holds that heading exactly once.
- The first run prints the heading at its start, and a run whose restore
  failed prints the value to rerun with.

### Affected users and systems

The agent that retries a failed checkpoint, and the Serena memory and
Basic-Memory note of a label. `smith-checkpoint/SKILL.md` states the
limitation in its "Other known limitations".

### Constraints

- No new state file, dependency or framework.
- A run without the new argument behaves as before.
- The concurrent-write race of the same paragraph is not changed.

### Open questions

- None.

### Out of scope

- The concurrent-write race: two checkpoints of one label can still drop an
  entry; the heading says nothing about order.
- Comparing the text of a skipped entry with the retry's text.
- Reading a label across Basic-Memory projects; the title lookup limit stays.
