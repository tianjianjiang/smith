# Intent: plan state that belongs to one session

## Problem

The plan hooks of `smith-ctx-claude` remember which plan a session works on
in a state file, `.plan-state-«key»`, under the plans directory of the
Claude configuration. `plan_state_key` in
`smith-ctx-claude/scripts/lib-context.sh` computes `«key»` from the working
directory alone. Two Claude Code sessions in the same directory therefore
read and write one file. A session that never loaded a plan is offered the
plan of the other session after `/clear`, the Stop hook counts the other
session's unchecked items against it, and a session whose plan is complete
overwrites the other session's record with an empty plan line. The headers
of `inject-plan.sh` and `on-session-clear.sh` already promise the opposite:
parallel sessions in one directory do not interfere with each other.

The checkpoint script `smith-checkpoint/scripts/write-checkpoint.sh` looks
the state file up with `session_key` called inside the Bash tool's shell, so
the key it computes is the key no hook ever wrote. It finds no plan, whoever
holds one.

## Proposed outcome

- A state file belongs to one Claude Code process in one directory. It still
  survives `/clear` and `/compact`, which keep the process.
- A session never receives, counts or erases a plan that another live
  session recorded.
- `write-checkpoint.sh` finds the plan of the session that runs it, by the
  same key the hooks write.
- The completed-plan branch of `enforce-clear.sh` and the reload flag's first
  line stay as they are; they now act on the session's own record only.

## Affected users and systems

Anyone who runs more than one Claude Code session in one directory or in
sibling worktrees of one repository, including background jobs. The hooks
`inject-plan.sh`, `enforce-clear.sh`, `on-plan-exit.sh` and
`on-session-clear.sh`, the library `lib-context.sh`, and the checkpoint
script `write-checkpoint.sh`.

## Constraints

- A state file written by a build before this change is not read afterwards;
  a session then falls back to the guess of `newest_adoptable_plan`, which
  already refuses plans another state file claims.
- Nothing the owner has not asked for is added: no new file, flag or setting.
- Files are moved aside, never erased (`smith-removal`).

## Open questions

- A new Claude Code process in the same directory (a restart, `--resume`,
  the background successor `enforce-clear.sh` starts) has a new process id
  and starts without a state file, where it used to read the directory's
  record. It gets its plan from the restore prompt, or from the guess of
  `newest_adoptable_plan`, which with several plans in one scope can name
  another plan than the one the earlier process worked on. Whether the
  owner wants a handover for a new process is open.
  Whether the process id changes on `/compact` is not observed; the
  documentation of `on-session-compact.sh` says the same process continues.

## Out of scope

- Wiring `smith-ctx-claude/scripts/test-inject-plan.sh` into the runner. It
  is not a `*.test.sh` file under a `tests/` folder, so the runner does not
  find it, and at `origin/main` 9 of its 216 scenarios fail (23 to 31, all
  about Ralph-loop resume and auto-exit output the hooks no longer produce). Fixing
  or retiring those scenarios is a separate subject. The new tests of this
  change live under `smith-ctx-claude/scripts/tests/`, which the runner finds.
- Moving the completed-plan branch of `enforce-clear.sh` or changing what the
  flag's first line means. Its premise, that a completed plan is not
  reloaded, holds; the harm came from the shared record, not from the branch.
- The `.pending-reload-*` flag, already keyed by process and directory
  through `session_key`.

## 2026-12-06: the hash step of the session key writes to a closed pipe

### Problem

`session_key` in `smith-ctx-claude/scripts/lib-context.sh` pipes its input
into the first hash command that works. On a machine without `md5`, the
reader of the first pipeline ends at once, the writer finds the pipe closed
and the shell prints `printf: write error: Broken pipe` on standard error,
in every hook and every test that calls `session_key`. The continuous
integration log of `enforce-clear.test.sh` shows the line five
times. The key itself is right: the next hash command is tried and answers.

### Proposed outcome

- A hash command that is missing, or stops reading, leaves nothing on
  standard error, and `session_key` still gives the same key as before.

### Affected users and systems

Every hook that sources `lib-context.sh` on a machine where `md5` is absent
(Linux), and the logs of the test runs there.

### Constraints

- The value of a key does not change: files named by it stay found.
- `set -o pipefail` of the library stays; every hook that sources it relies
  on the status of a pipeline.

### Open questions

- Whether `lib-context.sh` should set `pipefail` at all when a hook or test
  sources it, which changes the options of the caller, is not decided here.

### Out of scope

- Two tests, `context-warning.test.sh` and `on-session-compact.test.sh`, were
  reported to fail at random under parallel runs because of `pipefail`. 48
  runs in parallel at `origin/main` showed no failure, and the
  `echo "$OUT" | grep -q` pipelines they use write a few lines, which a pipe
  takes in one write. The report is not reproduced, so the library is not
  changed for it.

## 2026-12-06: the move-aside helpers, their report and their tests

### Problem

`move_file_to_temp` and `move_matching_to_temp` in
`smith-ctx-claude/scripts/lib-context.sh` replace every erasing call of the
hooks. When `mktemp -d` fails, `move_file_to_temp` renames the file beside its
old place to `.set-aside.«name».«pid».«random»` and still returns success.
The hook `on-session-clear.sh` then reports that file as removed, consumed or
swept, although it is still in the plans folder. The six sweeps of
`inject-plan.sh` have no test at hook level, and the test of the library
(`tests/smith-ctx-claude/scripts/lib-context.sh`) does not cover both moves failing, a name with a space or a newline, an expired
link in a sweep, or a library path inherited through `SMITH_CTX_LIB`.

### Proposed outcome

- A hook can tell how many files were renamed instead of moved, and the report
  of `on-session-clear.sh` says so wherever it also says removed or consumed.
- A move that fails both ways returns a failure.
- The sweeps of `inject-plan.sh` and the cases above are tested.

### Affected users and systems

A person who reads the `/clear` report of `on-session-clear.sh` on a machine
where `mktemp -d` fails. The hooks that source `lib-context.sh`.

### Constraints

- Nothing is erased; files are moved or renamed (`smith-removal`).
- No new file, flag or setting is added.

### Open questions

- Nothing clears `.set-aside.*` files, and nothing clears the temporary folders
  `mktemp -d` makes for single files. Whether a later sweep may move old
  `.set-aside.*` files to a temporary folder, or the owner wants them left for
  a person to look at, is not ruled.
- A sweep leaves a matching empty folder where `find -delete` used to remove
  it. The move-to-temp section of `tests/smith-ctx-claude/scripts/lib-context.sh` pins that a matching folder stays;
  whether an empty one should go is not ruled.

### Out of scope

- `smith-ctx-claude/scripts/test-inject-plan.sh`: not found by the runner, and
  its Tests 23 to 31 fail at `origin/main`.
- The failure branches of `write-reload-flag.sh` and `mark-session-restart.sh`
  have their own folders; those of `write-checkpoint.sh` belong to the
  checkpoint skill.
