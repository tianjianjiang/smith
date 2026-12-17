# Spec: write-checkpoint.sh messages about moved files

> The code is `smith-checkpoint/scripts/write-checkpoint.sh`; the tests are in
> `tests/smith-checkpoint/scripts/write-checkpoint.sh`, case T6.

## §moved-aside-wording

**EARS**: When an identical worktree memory is moved out of the worktree, the
script shall print `Moved aside duplicate worktree memory: «name»` on stderr and
shall count it as `set aside` in the line `Relocated worktree memories: moved
«n», set aside «n», renamed «n»` of the Reload block; it shall not use the word
`Removed` for it.

**GWT**:
- Given worktree memories `a.md`, `b.md`, `c.md`; the primary has `b.md`
  identical and `c.md` different
- When the script runs
- Then stderr holds `Moved aside duplicate worktree memory: b.md`, holds no
  `Removed duplicate`, and the Reload block has `moved 1, set aside 1, renamed 1`

## §no-temp-folder

**EARS**: If an identical worktree memory cannot be moved aside because
`mktemp -d` fails or the move fails, then the script shall print `Error: could
not move aside the identical worktree memory «path»`, the counts so far and
`no backend was written`, leave the file in place, call no backend, and exit 1.

**GWT**:
- Given an identical `dup.md` in the worktree and in the primary checkout, and
  a `mktemp` that fails for `-d`
- When the script runs
- Then the exit status is 1, stderr holds the error and `no backend was
  written`, `dup.md` is still in the worktree, and no backend argument file
  exists

## §backup-warning-wording

**EARS**: If an old backup cannot be moved aside, then the script shall warn
`could not move old backup aside` and continue.

**GWT**:
- Given more backups than the number kept, and a failing move
- When the script prunes
- Then the warning names the backup and says it could not be moved aside

The first two scenarios are carried out by the tests; the third is a wording
change of a branch that the tests do not run.

## 2026-12-17: retry with `at=`

> The code is `smith-checkpoint/scripts/write-checkpoint.sh`; the tests are in
> `tests/smith-checkpoint/scripts/write-checkpoint.sh`, cases R1 to R10. The
> heading form is `ENTRY_HEADING_PATTERN` in the script.

## §retry-skip-held

**EARS**: Where `at=«timestamp»` is given, when a backend's newest entry has
the heading `## «timestamp»`, the script shall not write that backend, and
shall write the other backend, so that each backend holds that heading once.

**GWT**:
- Given Serena's newest entry is `## «T»` and Basic-Memory holds no entry of it
- When the script runs with `at=«T»`
- Then Serena is not written, Basic-Memory is written once with `## «T»`, and
  each store holds one entry headed `## «T»`

Cases R1 (both hold it: nothing written, exit 0), R2 (only Serena holds it),
R3 (only Basic-Memory holds it) and R4 (neither: both written) carry the four
combinations.

## §retry-first-checkpoint

**EARS**: Where `at=«timestamp»` is given and a backend has no prior document,
the script shall write that backend with the heading `## «timestamp»`.

**GWT**:
- Given a label no backend holds
- When the script runs with `at=«T»`
- Then both stores hold one entry headed `## «T»` (R5)

## §retry-no-foreign-rollback

**EARS**: If Basic-Memory fails after the script skipped Serena, then the script
shall leave Serena's document as it is and exit 1.

**GWT**:
- Given Serena holds `## «T»` and Basic-Memory's write fails
- When the script runs with `at=«T»`
- Then Serena's store is unchanged and the exit status is 1 (R6)

## §retry-malformed-at

**EARS**: If `at=` is not of the form `YYYY-MM-DDThh:mm:ss±hh:mm`, then the
script shall exit 1 with `Error: at=`, before any backend is read or written.

**GWT**:
- Given `at=2026-12-17T10:00:00+0900` (offset without a colon)
- When the script runs
- Then the exit status is 1, stderr holds `Error: at=`, and no backend was
  called (R7; also a value with a trailing newline and `at=--help`)

## §retry-heading-printed

**EARS**: When the script starts a write, it shall print on stderr
`Checkpoint entry heading: «timestamp» (retry with at=«timestamp»)`; if a
restore fails, the error shall also print `rerun with at=«timestamp»`.

**GWT**:
- Given a run
- When it starts
- Then stderr holds the line with the timestamp that heads the entry (R8)
- Given a Serena restore that fails
- When the script exits 1
- Then stderr holds `rerun with at=«T»` for the `T` of that run (R9)

R10: when `at=«T»` is given and this run wrote Serena, a Basic-Memory failure
still rolls Serena back to its prior document.
