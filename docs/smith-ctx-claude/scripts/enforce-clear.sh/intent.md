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
  `smith-ctx-claude/references/auto-context-reset/` records them.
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

- None for the owner beyond the wording of the new Orca messages, which the
  owner approves before they are committed.

### Out of scope

- A fallback to T3 Code: the launch of a successor replaces the typed path
  it was meant to back up.
- Handing the plan state to a successor: decided against in
  [2026-12-15-no-plan-state-handover](adr/2026-12-15-no-plan-state-handover.md);
  the checkpoint names the plan.
