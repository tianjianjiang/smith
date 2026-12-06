# Spec: enforce-clear.sh hardening

Authoritative code: `smith-ctx-claude/scripts/enforce-clear.sh`. Tests:
`smith-ctx-claude/scripts/tests/enforce-clear.test.sh`,
`enforce-clear-dispatch.test.sh`, `enforce-clear-state-dispatch.test.sh`.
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
