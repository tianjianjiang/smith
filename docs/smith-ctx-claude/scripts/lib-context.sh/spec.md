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
