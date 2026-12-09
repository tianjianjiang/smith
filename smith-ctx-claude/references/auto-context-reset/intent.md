# Intent: One continuation per checkpoint for the automatic context reset

Status: draft.

## Problem

When a Claude Code session nears its context limit, the automatic context
reset asks it to save a checkpoint and hands the work to a new session. The
reset cannot tell what the session has already done, and the person running
the session sees three failures:

- A checkpoint still being checked is taken for one never started. The
  session is asked again while it checks, and it saves the checkpoint before
  the checks finish.
- A session whose work has already moved on is taken for one that has not.
  The same work goes to more than one new session, and those sessions compete
  for one working copy.
- A checkpoint saved just before the request is taken for an outdated one.
  The work is not handed on at all.

The earlier session is also never told, in a way it reads, that its work has
moved, so it carries on.

## Proposed outcome

- A checkpoint's checks finish without the session being interrupted or
  asked again.
- Each saved checkpoint leads to at most one new session, and the earlier
  session learns that its work moved and stops.
- A checkpoint is handed on only while the session has done nothing since
  saving it.
- Each checker of a checkpoint sees only what it is meant to see.
- The same situation always gets the same answer from the reset.

## Affected users and systems

- People who run long Claude Code sessions with the automatic context reset,
  in every profile that uses it.
- The checkpoint procedure and the automatic context reset of this
  repository.

## Constraints

- Restoring a session after a manual reset keeps working as it does now.
- Setting it up in a profile stays as it is now.
- No new dependency.

## Correction of 2026-12-07

After the change merged (pull request 385), parts of `plan.md` and `spec.md`
still read as if it were in review, one check of `plan.md` matched an
unrelated word, a question about the erase scan stayed open although it is
settled, three counts of recorded writes were left unexplained, and two
behaviours of `enforce-clear.sh` were not stated. `plan.md` ends with the
section that corrects them.

## Open questions

- When two stops of one session overlap, can both start a background
  session? `smith-ctx-claude/scripts/ctx-reset-state.sh` reads the session's
  record and rewrites it without a lock, so by reading the code both can
  find the checkpoint not yet continued; no test runs two stops at once.
  Whether to prevent it is not decided.
- When the attempt to start a background session leaves no outcome, the
  record stays `continued` with no session named, and every later stop is
  allowed with a notice that the attempt is not repeated. Whether the person
  is to be told more, or the attempt repeated, is not decided.
- When a checkpoint procedure is abandoned, the record stays `checkpointing`
  and every later stop is allowed with the in-progress notice. This is the
  behaviour today and no change is asked for; whether it should end some
  other way is not decided.
- What makes the reset in Orca "too fragile", so that the reset falls back
  to T3 Code (`evals/smith-ctx-claude/references/auto-context-reset/README.md`, "Fresh
  context in a T3 Code thread"), is not agreed.
- Whether to remove the older path of `smith-ctx-claude/scripts/enforce-clear.sh`
  (the file-time comparison of `.pending-reload-«key»` and
  `.pending-memory-restore-*` files) is not decided. It still exists and
  `spec.md` keeps it.

## Out of scope

Each of these was found done or false at `origin/main` and is not built:

- Approval of the codes `SMITH_CTX_CHECKPOINT_WRITTEN`,
  `SMITH_CTX_ALREADY_CONTINUED` and `SMITH_CTX_CHECKPOINT_IN_PROGRESS`: the
  table "Outcome codes" of `spec.md` lists each as "new, approved", and
  `smith-ctx-claude/scripts/ctx-reset-state.sh` emits each. The codes
  `SMITH_CTX_STATE_MISSING` and `SMITH_CHECKPOINT_AUDIT_ROUND_VOID` are not
  in that table (the Decision "Outcome codes" removes them) and
  `git grep` finds them in no script.
- The open question about this folder's `intent.md` that an earlier version
  carried: it already read "None" before this correction.
- The paused earlier `/smith-ship` of this change: pull request 385 merged
  it.
