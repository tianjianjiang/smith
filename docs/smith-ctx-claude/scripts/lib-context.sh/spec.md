# Spec: plan state that belongs to one session

Authoritative code: `smith-ctx-claude/scripts/lib-context.sh`
(`plan_state_key`, `session_key`), `smith-ctx-claude/scripts/lib-plan.sh`
(`save_state_file`), the four hooks that read the state file, and
`smith-checkpoint/scripts/write-checkpoint.sh` (`detect_active_plan`). The
tests are `smith-ctx-claude/scripts/tests/lib-context.test.sh` and
`smith-checkpoint/scripts/tests/write-checkpoint.test.sh`. The decision is
`adr/2026-12-06-plan-state-per-session.md`.

## §state-key-per-session

**EARS**: The plan state key shall differ between two Claude Code processes
in one directory, and shall be equal for one process and one directory.

**GWT**:
- Given the directory `D` and the process ids 111 and 222
- When `plan_state_key D` runs with each id
- Then the two keys differ, and a second run with 111 returns the first key

## §no-handover

**EARS**: When a session reads plan state in a directory where another
session recorded a plan, the hooks shall not name, count or load that plan.

**GWT**:
- Given process 111 recorded plan `P` with unchecked items in the state file
  for directory `D`
- When `on-session-clear.sh` and `enforce-clear.sh` run as process 222 in `D`
- Then the output of `on-session-clear.sh` does not name `P`, and the Stop
  reason of `enforce-clear.sh` carries no pending count

## §survives-clear

**EARS**: When a session is cleared, the hooks shall find the plan that the
same process recorded before the clear.

**GWT**:
- Given process 111 recorded plan `P` under session id `s1`
- When `on-session-clear.sh` runs as process 111 with session id `s2`
- Then its output names `P`

## §own-record-only

**EARS**: When `enforce-clear.sh` finds the session's plan completed, it
shall change only that session's state file.

**GWT**:
- Given process 111 recorded a completed plan and process 222 recorded plan
  `P` in the same directory
- When `enforce-clear.sh` blocks as process 111
- Then the state file of process 222 still names `P`

## §new-process-finds-no-record

**EARS**: When a session runs in a new Claude Code process, the hooks shall
find no plan state recorded by an earlier process, and the plan shall come
from the restore prompt or from `newest_adoptable_plan` in
`smith-ctx-claude/scripts/lib-plan.sh`.

**GWT**:
- Given process 111 recorded plan `P` in directory `D` and ended
- When `on-session-clear.sh` runs as the new process 222 in `D`
- Then it reads no state file of process 111, and writes none for 222

## §checkpoint-reads-own-state

**EARS**: Where `write-checkpoint.sh` is run without `plan=`, it shall read
the state file under the key the hooks wrote for the process named by
`_SMITH_PPID` or `CLAUDE_PID`, and shall read none when neither is numeric.

**GWT**:
- Given a state file written under `plan_state_key` for process 54321 in the
  current directory, naming plan `P`
- When `write-checkpoint.sh` runs with `_SMITH_PPID=54321`, and again with
  no process id set
- Then the entry names `P` the first time and no plan the second time

## §session-key-silent

**EARS**: When a hash command of `session_key` is missing or stops reading
its input before it ends, the function shall write nothing to standard error
and shall give the key that the next working hash command computes.

**GWT**:
- Given a `md5` that exits at once without reading, a working `shasum` and an
  input of one million characters, with `SIGPIPE` ignored as a hook runner may
  have it
- When `session_key` runs
- Then standard error stays empty and the key is not empty, and it equals the
  key of the same call with `SIGPIPE` not ignored

The test is `smith-ctx-claude/scripts/tests/lib-context.test.sh`, case
`session-key-silent-when-hash-command-fails`. The decision is
`adr/2026-12-06-silence-hash-writer.md`.

## §set-aside-counted

**EARS**: When `move_file_to_temp` renames a file to a `.set-aside.*` name
because no temporary folder could be made, the function shall add one to
`SET_ASIDE_COUNT` and return success; when it moves the file to a temporary
folder, it shall leave the count as it is; when both moves fail it shall
return a failure and leave the file where it is.

**GWT**:
- Given a file, a `mktemp` that fails for `-d`, and `SET_ASIDE_COUNT` of 0
- When `move_file_to_temp` runs on the file in the caller's shell
- Then the file is beside its old place as `.set-aside.«name».*`, the count
  is 1, and with a working `mktemp` the count stays 0
- And with a `mv` that always fails, the function returns non-zero and the
  file is unchanged

The test is `smith-ctx-claude/scripts/tests/move-to-temp.test.sh`. The
decision is `adr/2026-12-06-count-set-aside.md`.

## §names-and-links

**EARS**: The helpers shall move a file whose name holds a space, a newline or
a leading dash, and a link itself rather than what it points to, in both the
single-file call and a sweep.

**GWT**:
- Given files named `a file with spaces`, `a«newline»b` and `-dash`, and an
  expired link to a file
- When `move_file_to_temp` and `move_matching_to_temp` run on them
- Then every name is moved, and the file the link points to is unchanged

## §library-path-inherited

**EARS**: Where `SMITH_CTX_LIB` names a file, `lib-plan.sh` shall load its
functions from that file; if the file is absent it shall stop with status 1 and
name the path.

**GWT**:
- Given `SMITH_CTX_LIB` set to a copy of `lib-context.sh` with one added
  function, and again to a path that does not exist
- When `lib-plan.sh` is sourced
- Then the added function and `move_file_to_temp` exist the first time, and
  the second time the source stops with status 1 and `lib-context.sh not found at «path»`

## §sweeps-at-hook-level

**EARS**: When `inject-plan.sh` runs, it shall move every `.pending-reload-*`
older than 60 minutes, `.plan-state-*` and `.model-*` older than 1440 minutes,
`.pending-reload-*.exit-marker` older than 5 minutes, and
`.session-restart-*` and `.sr-tmp.*` older than 60 minutes out of the plans
folder, and shall leave younger ones; where `mktemp -d` fails the expired files
stay on disk under `.set-aside.*` names and the hook still succeeds.

**GWT**:
- Given the six kinds of file, each older than its limit, and younger ones of
  four kinds
- When the hook runs with a working `mktemp`, and again with one that fails for `-d`
- Then the older files are gone from their names, the younger stay, and the
  second time each older file exists as `.set-aside.«name».*`

The test is `smith-ctx-claude/scripts/tests/inject-plan-sweeps.test.sh`.
