# Intent: the flag-removal hint of the session-clear hook

Status: proposed on 2026-12-06.

## Problem

At `/clear`, `smith-ctx-claude/scripts/on-session-clear.sh` offers
checkpoint flags that belong to this repository but were not consumed. For
a chosen flag it tells the agent to run
`/usr/bin/trash "«plans folder»/.pending-memory-restore-«flag»"`. That
command cannot work in two cases:

- The folder path in the hint is a display copy, cut at 300 characters and
  stripped of control characters (`_mr_clean` and `_mr_plans_shown` in the
  script). When the real path is longer or holds such characters, the
  printed path names no existing folder, so the command moves nothing.
- `/usr/bin/trash` exists on macOS 15 and later only
  (`smith-undoable/SKILL.md`, "Limits"). Elsewhere the command fails.

The flag then stays in the plans folder, and the agent has no working way
to remove it.

## Proposed outcome

- A hint names a command only when that command can work: the path in it
  is the real path, and the program it runs exists.
- Where the path cannot be printed in full, the hint gives no command and
  asks for the flag to be moved out of the plans folder.
- Where `/usr/bin/trash` is absent, the hint gives a move into a scratch
  folder made with `mktemp -d`, the fallback `smith-undoable/SKILL.md`
  names.

## Affected users and systems

- Agents that receive the `/clear` directive from the hook, and the people
  who follow it, on macOS and on Linux.
- `smith-ctx-claude/scripts/on-session-clear.sh` and its test,
  `smith-ctx-claude/scripts/test-inject-plan.sh`.

## Constraints

- No erasing command: a flag is moved or sent to the Trash
  (`smith-undoable/SKILL.md`).
- A move must not overwrite (`mv -n`).
- The wording of the hint stays one line of the existing directive.
- Only the hint changes; flag scanning, offering and consumption stay as
  they are.

## Open questions

None.

## Out of scope

- The other sentences of `on-session-clear.sh` that print
  `${_mr_plans_shown}`. They name a folder for reading, not a command to
  run.
- A Trash command for platforms other than macOS.

## 2026-12-06: a bare resume with several candidates

### Problem

After `/clear`, a first message of only "resume" must lead to a question
about which checkpoint or plan to resume, not to a resume of one of them.
The hook already asks when several checkpoint flags match the working
directory (`smith-ctx-claude/scripts/on-session-clear.sh`, the
"Multiple /smith-checkpoint flags" branch). It does not ask when no flag
matches: it then lists the recent plans "for reference if user asks" and
states no rule for a bare resume. In that case the agent picked one
plan, and the resume went to the wrong work thread.

### Proposed outcome

- When the hook lists two or more plans and no flag was restored, its
  output tells the agent: for a first message that only asks to resume,
  ask which plan to resume, with the plans as options, and do not pick
  one.
- Where the agent cannot ask, it lists the plans and resumes none.
- With one plan or none, the output stays as it is.

### Affected users and systems

- Agents that receive the `/clear` directive, and the people who answer
  its question.
- `smith-ctx-claude/scripts/on-session-clear.sh` and its test,
  `smith-ctx-claude/scripts/test-inject-plan.sh`.

### Constraints

- Only the text of the directive changes; flag scanning, plan listing and
  consumption stay as they are.
- The hook runs before the first message, so it cannot see the word
  "resume"; the rule is given to the agent as an instruction.

### Open questions

- Which existing function the owner meant by "smith already has this
  function" is not recorded. The checkpoint-flag question is the one
  that exists; this section extends the same behaviour to the plan list.
- Whether the label listing and ask rule of the other tool that writes
  checkpoints without a flag are wanted. That tool is in another
  repository.

### Out of scope

- The other tool's side (a label listing and an ask rule in its skill):
  not part of this repository.
- The `smith-recon` scope question (`smith-recon/SKILL.md`) and the plan
  adoption refusal in `smith-ctx-claude/scripts/inject-plan.sh`: both
  already ask or refuse, and neither runs at `/clear`.
- Flag matching: the multi-flag question already
  does what the requirement asks for flags.
