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

- What the hook should do for a session hosted in Orca. Today a foreground
  session, in Orca or not, is told to checkpoint and type `/clear`; only a
  background session gets a successor, started with `claude --bg`. A
  foreground Orca tab could be opened with `orca agent launch --agent claude
  --surface terminal`, but that command types a bare `claude` in a new
  terminal. The successor would then run under whatever profile that bare
  command resolves to, not under the profile (`CLAUDE_CONFIG_DIR`) of the
  session it continues; the hook cannot guarantee the profile from inside.
  Whether to widen the gate to foreground Orca sessions, and how to carry the
  profile, is for the owner to decide. Nothing is built for it here.

## Out of scope

- A foreground Orca successor (see Open questions); the launcher stays
  `claude --bg`.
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
