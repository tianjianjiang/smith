# Spec: write-checkpoint.sh messages about moved files

> The code is `smith-checkpoint/scripts/write-checkpoint.sh`; the tests are in
> `smith-checkpoint/scripts/tests/write-checkpoint.test.sh`, case T6.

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
