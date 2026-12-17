# Spec: enforce-clear.sh hardening

Authoritative code: `smith-ctx-claude/scripts/enforce-clear.sh`. Tests:
`tests/smith-ctx-claude/scripts/enforce-clear.sh`,
`tests/smith-ctx-claude/scripts/enforce-clear.sh`.
The state machine and codes stay as in
`smith-ctx-claude/references/auto-context-reset/spec.md`.

Requirements are shipped in two units, each its own pull request: the
repairs (EC-1 to EC-4, EC-6) and the stop verdict (EC-5).

## EC-1 Input without a session id (repairs)

When the hook input has no `session_id`, the hook shall read `cwd`,
`transcript_path` and `stop_hook_active` from their own fields.

- Given a transcript at the critical threshold and an input with `cwd` and
  `transcript_path` but no `session_id`
- When the hook runs on a stop that is not a continuation
- Then it blocks, and the pending-reload flag records that `cwd`.

## EC-2 Name of the successor (repairs)

The hook shall pass the successor's name as the single argument
`--name=«time» «label»`, or `--name=«label»` when no restore flag exists.

- Given a checkpoint whose label is `-zq_dashed` and no restore flag
- When the hook starts the successor
- Then the argument is `--name=-zq_dashed` and `--` follows it.

## EC-3 Restore flag location (repairs)

Where the session state names a restore flag, the hook shall read and move it
only when it is a `.pending-memory-restore-*` file directly in the flags
folder; otherwise it shall treat the checkpoint as having no restore flag.

- Given a state whose `flag` is a file outside the flags folder holding a
  checkpoint time
- When the hook starts the successor
- Then the name carries no time, and the file is neither changed nor moved.

## EC-4 Session summary (repairs)

The hook shall add a session summary to a block only when the facts script
printed something to summarise.

- Given a facts script that prints nothing
- When the hook blocks at the threshold
- Then the block has no `additionalContext`.

## EC-5 Stop blocked by another hook (stop verdict)

When the context is at or above the critical threshold and the latest stop
batch holds only errors of other hooks, the older dispatch path shall start no
successor and print nothing.

- Given a pending-reload file, a fresh restore flag, a transcript at the
  threshold whose latest stop record carries another hook's error
- When a continuing stop reaches the hook
- Then `claude` is not called and the restore flag stays.

## EC-6 Dead code (repairs)

`enforce-clear.sh` shall define no function that nothing calls.

- Given the script
- When `check_resume_allowed` is searched with `git grep`
- Then there is no match.

## Update of 2026-12-15

Authoritative code: `smith-ctx-claude/scripts/enforce-clear.sh` and
`smith-ctx-claude/scripts/ctx-reset-state.sh`. Tests:
`tests/smith-ctx-claude/scripts/ctx-reset-state.sh` (EC-7) and
`tests/smith-ctx-claude/scripts/enforce-clear.sh` (EC-8 to
EC-11), with `claude` and `orca` stubbed on `PATH`. Decisions:
[2026-12-08-orca-successor-profile-guard](adr/2026-12-08-orca-successor-profile-guard.md)
and [2026-12-15-state-lock](adr/2026-12-15-state-lock.md). Shipped in two
units: EC-7, then EC-8 to EC-11.

## EC-7 Overlapping stops (race)

When several stops of one session reach `ctx-reset-state.sh` at the same
time, the script shall answer `dispatch` to at most one of them for one
checkpoint, and shall answer the others as the state after that one gives.

- Given a session in `checkpointed`, not worked, and 20 `stop high=1
  dispatch=on worked=0` events started at the same moment
- When all of them finish
- Then exactly one answered `dispatch`, and each other answered
  `allow SMITH_CTX_ALREADY_CONTINUED continued`.

When the script cannot take the record's lock within its wait, it shall
answer `unspecified` and change nothing.

- Given a lock directory held by a live process
- When an event arrives and the wait ends
- Then the answer is `unspecified - lock` and the record is unchanged.

A lock whose recorded process has gone shall be moved aside, not waited for.

- Given a lock directory naming a process that does not exist
- When an event arrives
- Then the event is answered by the state, and the old lock is no longer in
  place.

When several events find the same dead holder at once, only one shall move
the lock aside, and none shall move a lock that a newer event has taken.

- Given a checkpointed record, a lock naming a process that does not exist,
  and 20 `stop high=1 dispatch=on worked=0` events started at the same moment
- When all of them finish
- Then exactly one answered `dispatch`.

The lock shall use an O_EXCL file (`set -C`) instead of `mkdir`, and
the EXIT trap shall release the lock only when the file's recorded PID
matches the current process.

- Given a lock file held by a live process (this test's own PID)
- When a stop event times out waiting for the lock and the script's EXIT
  trap fires
- Then the lock file still exists and its PID is unchanged.

An empty lock file older than one minute shall be recovered.

- Given an empty lock file with a modification time more than one minute ago
- When an event arrives
- Then the event is answered by the state, and the empty file is gone.

A fresh empty lock file shall not be recovered.

- Given an empty lock file created just now
- When an event arrives and the wait ends
- Then the answer is `unspecified - lock` and the file is unchanged.

A stale recovery guard older than one minute shall be moved aside.

- Given a recovery guard file with a modification time more than one minute
  ago and a lock file naming a dead process
- When an event arrives
- Then the stale guard is gone and the event is answered by the state.

## EC-8 Orca host (Orca launch)

Where the session is hosted in Orca, that is `ORCA_TERMINAL_HANDLE` is
non-empty in the hook, `CLAUDE_JOB_DIR` is unset, dispatch is not turned off
and the profile is shown to stay the same (EC-9), the hook shall start the
successor with `orca agent launch --agent claude --worktree current` and
the restore prompt, and treat an exit status of zero as a recognized launch.

- Given a foreground session in an Orca host at the threshold, a checkpoint
  with no later tool call, and a stub `orca` that reports the system account
- When the hook answers the stop
- Then the stub `orca` was called with `agent launch`, `--agent claude`
  and `--worktree current`, `claude` was not called, and the state is
  `continued`.

A background session keeps `claude --bg`.

- Given `CLAUDE_JOB_DIR` set and `ORCA_TERMINAL_HANDLE` set
- When the hook dispatches
- Then `claude --bg` runs and `orca agent launch` does not.

## EC-9 Profile guard (Orca launch)

The hook shall treat the profile as shown to stay the same only when
`CLAUDE_CONFIG_DIR` is unset in the hook and `orca account list --agent
claude --json` reports `activeAccountId` as null. In every other case it
shall start no successor.

- Given an Orca host with `CLAUDE_CONFIG_DIR` set
- When the hook answers a stop at the threshold with a checkpoint written
- Then `orca agent launch` is not called, and the answer is the text of a
  foreground session today: the user is told to `/clear`.

The same holds when `orca` is missing or does not answer, and when
`activeAccountId` is not null or absent.

## EC-10 Fallback (Orca launch)

A session outside Orca and not in the background, and a session whose guard
fails, shall get the block reason and the checkpoint notice they get today.

- Given a foreground session outside Orca at the threshold
- When the hook blocks, then after a checkpoint answers the next stop
- Then neither `claude` nor `orca` is called, and the texts are unchanged.

## Corrections of existing statements

- The abandoned `checkpointing` state and the older path are kept: see
  [2026-12-15-keep-checkpointing-state](adr/2026-12-15-keep-checkpointing-state.md)
  and [2026-12-15-keep-older-path](adr/2026-12-15-keep-older-path.md).
  The way out of `checkpointing` is any later `checkpoint-written` event.

## EC-11 Notices name the session that was not started (Orca launch)

The notices that say no session was started shall name a new Orca session in
an Orca host, and a background session elsewhere; the codes and every other
word stay. They are `SMITH_CTX_TRANSCRIPT_UNREADABLE`,
`SMITH_CTX_TRANSCRIPT_FORMAT_UNKNOWN`, `SMITH_CTX_PENDING_RELOAD_MISSING`,
`SMITH_CTX_CONTEXT_UNMEASURED`, `SMITH_CTX_CONTEXT_NO_LONGER_CRITICAL`,
`SMITH_CTX_NO_CHECKPOINT`, and `SMITH_CTX_ALREADY_CONTINUED` when no
successor is recorded.

- Given an Orca host and a session blocked at the threshold with no
  checkpoint written
- When a continuation stop reaches the hook
- Then the `SMITH_CTX_NO_CHECKPOINT` notice names a new Orca session; in a
  background session it still names a background session.
