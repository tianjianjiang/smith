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
- Files are moved aside, never erased (`smith-undoable`).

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
