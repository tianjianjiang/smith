# Intent: harden the successor launch and the input handling of enforce-clear.sh

## Problem

`smith-ctx-claude/scripts/enforce-clear.sh` is the Stop hook that blocks a
session at the context threshold and, in a background session, starts a
successor from the checkpoint. Review of the state-based rewrite left
several small defects in it:

- A hook input without a `session_id` shifts every later field one place to
  the left, because the shell's `read` collapses an empty tab-separated field.
  The hook then reads the working directory as the session id and goes
  silent.
- The successor's name is passed as the separate argument after `--name`.
  A checkpoint label that starts with `-` can be read by the command line as
  an option; whether it is was never verified.
- The restore flag named in the session state file is read and moved without
  a check that it lies in the flags folder.
- When the facts script prints nothing, the block carries the summary
  `Session: ` with no content, and `|| echo ""` after the facts script has no
  effect.
- `check_resume_allowed` has no caller.
- Above the critical threshold the older dispatch path starts a successor
  before it asks whether the latest stop was blocked by this hook.

## Proposed outcome

- The hook reads every field of its input in place, whether or not
  `session_id` is present.
- The successor's name is one `--name=«value»` argument, so no label can be
  read as an option.
- Only a restore flag inside the flags folder is read or moved.
- A block carries a session summary only when the facts script gave one.
- The unused function is gone.
- The older dispatch path starts no successor when the latest stop was
  blocked by another hook only.

## Affected users and systems

Users of `smith-ctx-claude` whose sessions reach the context threshold;
`smith-mode-plan-claude/references/HOOKS.md`, which quotes the launch
command; the tests of `smith-ctx-claude/scripts/tests/enforce-clear*.test.sh`.

## Constraints

- A behaviour change is fixed test first.
- The gate that decides when a successor is dispatched
  (`auto_reset_dispatch_enabled`) stays as it is.
- The facts script and the checkpoint scripts are not changed.

## Open questions

- None left from this section: the question on a foreground session hosted
  in Orca is answered in "Update of 2026-12-15" below.

## Out of scope

- A foreground Orca successor: answered in "Update of 2026-12-15" below.
- A label in the successor's prompt (check on the checkpoint label beyond
  the no-newline check): the label is written by the checkpoint script of the
  same user into that user's flags folder and is handed to that user's own
  session, so it crosses no trust boundary; the wording around it is fixed
  text. Not changed.
- Matching the tool-use identity of the call that wrote the checkpoint
  instead of file name plus timestamp: a design suggestion from a review
  tool that smith no longer runs; the limits stay as `spec.md` of
  `docs/smith-ctx-claude/scripts/enforce-clear.sh/` records them.
- `PLAN_CONTEXT_THRESHOLD_KB` in `smith-mode-plan-claude/references/HOOKS.md`:
  the variable is named there and in no script (`git grep` finds only
  HOOKS.md), which belongs to the plan-injection hook, not to
  `enforce-clear.sh`. Reported, not changed.
- "Every block reason starts with a code" in HOOKS.md: the sentence is no
  longer there on `origin/main`.

## Update of 2026-12-15: Orca successor, overlapping stops, state decisions

### Problem

- A foreground session hosted in Orca that reaches the context threshold is
  told to checkpoint and then to type `/clear`. Typing into the terminal was
  found too fragile, and no successor is started for it.
- A successor started through Orca would run under the account Orca selects
  for new launches, which can differ from the account of the session it
  continues.
- Two stops of one session that overlap can both start a successor: the
  state record is read and rewritten with no lock, and no test runs two
  stops at once.
- Three questions stayed open: an abandoned checkpoint procedure leaves the
  record in `checkpointing`; the older file-time path still exists; and a
  successor, being a new process, finds no plan-state record.

### Proposed outcome

- In an Orca host, a successor is started with Orca's agent launcher, for
  the same agent, in the same worktree, only when the successor is shown to
  keep the profile of the session it continues. Otherwise none is started
  and the user is told to `/clear`, as today.
- A background session keeps its launcher.
- At most one successor follows one checkpoint, however the stops overlap.
- The three open questions are decided with the least change, and the
  documents say why.

### Constraints

- A behaviour change is fixed test first; no test starts a real successor.
- No hook registration and no `settings.json` changes.
- No local command routing of any person is named.
- A shell function or alias that remaps the agent command in the terminal
  Orca opens cannot be seen from the hook; this stays a named limit.

### Open questions

- None.

### Out of scope

- A fallback to T3 Code: the launch of a successor replaces the typed path
  it was meant to back up.
- Handing the plan state to a successor: decided against in
  [2026-12-15-no-plan-state-handover](adr/2026-12-15-no-plan-state-handover.md);
  the checkpoint names the plan.

## Update of 2026-12-17: replace mkdir lock with O_EXCL file lock

### Problem

The stop lock of `ctx-reset-state.sh` dispatches more than once on Linux CI.
Five CI failures on GitHub's ubuntu-latest (bash 5.3.9, ext4, coreutils 9.7)
show 2 or 3 dispatches for one checkpoint.  A diagnostic experiment (PR #564)
ran 1200 rounds each for a `mkdir` arm and an O_EXCL (`set -C`) arm: `mkdir`
failed 7 times (0.58%), O_EXCL failed 0 times.  The cause inside `mkdir` on
that runner was not determined.

### Proposed outcome

The `mkdir` directory lock is replaced by a `set -C` (O_EXCL) file lock.
`release_lock` reads the PID from the file and releases only when it matches
the current process.  Recovery uses an O_EXCL guard file with the same
structure.

### Constraints

- No erasing command.
- A behaviour change is fixed test first.
- bash 3.2 compatible.

### Open questions

- None.

### Out of scope

- Determining the cause inside `mkdir` on the CI runner: the diagnostic
  traces show two processes both reporting `mkdir` success at attempt 0,
  but the mechanism was not found.  The O_EXCL file lock avoids the
  primitive entirely.

## 2026-11-23: moved from `smith-ctx-claude/references/auto-context-reset/intent.md`

### Intent: One continuation per checkpoint for the automatic context reset

Status: draft.

#### Problem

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

#### Proposed outcome

- A checkpoint's checks finish without the session being interrupted or
  asked again.
- Each saved checkpoint leads to at most one new session, and the earlier
  session learns that its work moved and stops.
- A checkpoint is handed on only while the session has done nothing since
  saving it.
- Each checker of a checkpoint sees only what it is meant to see.
- The same situation always gets the same answer from the reset.

#### Affected users and systems

- People who run long Claude Code sessions with the automatic context reset,
  in every profile that uses it.
- The checkpoint procedure and the automatic context reset of this
  repository.

#### Constraints

- Restoring a session after a manual reset keeps working as it does now.
- Setting it up in a profile stays as it is now.
- No new dependency.

#### Correction of 2026-12-07

After the change merged (pull request 385), parts of `plan.md` and `spec.md`
still read as if it were in review, one check of `plan.md` matched an
unrelated word, a question about the erase scan stayed open although it is
settled, three counts of recorded writes were left unexplained, and two
behaviours of `enforce-clear.sh` were not stated. `plan.md` ends with the
section that corrects them.

#### Open questions

- When two stops of one session overlap, can both start a background
  session? Yes by reading the code; decided and fixed in "Update of
  2026-12-15" of `docs/smith-ctx-claude/scripts/enforce-clear.sh/intent.md`.
- When the attempt to start a background session leaves no outcome, the
  record stays `continued` with no session named, and every later stop is
  allowed with a notice that the attempt is not repeated. Whether the person
  is to be told more, or the attempt repeated, is not decided.
- When a checkpoint procedure is abandoned, the record stays `checkpointing`
  and every later stop is allowed with the in-progress notice. Kept:
  `docs/smith-ctx-claude/scripts/enforce-clear.sh/adr/2026-12-15-keep-checkpointing-state.md`.
- The reset in Orca "too fragile" (typing `/clear` into the terminal): the
  launch of a successor replaces that path and no T3 Code fallback is built.
  `docs/smith-ctx-claude/scripts/enforce-clear.sh/adr/2026-12-08-orca-successor-profile-guard.md`.
- The older path of `smith-ctx-claude/scripts/enforce-clear.sh` is kept:
  `docs/smith-ctx-claude/scripts/enforce-clear.sh/adr/2026-12-15-keep-older-path.md`.

#### Out of scope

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
