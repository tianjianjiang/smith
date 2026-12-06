# Intent: correct the stale auto-mode claim in smith-ctx-claude/REFERENCE.md

Status: proposed on 2026-12-06.

## Problem

The `auto` permission mode line of `smith-ctx-claude/REFERENCE.md` says auto
mode "Requires v2.1.83+, Max/Team/Enterprise/API plan". The official page
https://code.claude.com/docs/en/permission-modes.md no longer restricts auto
mode to those plans. It gives a different version (v2.1.283, for the built-in
starting mode) and adds requirements the line does not mention: a supported
model, and an administrator switch-off. A reader who follows the line
concludes that a Pro user cannot use auto mode.

## Proposed outcome

The `auto` line gives the requirements the official page gives today, and
still names where `defaultMode: "auto"` takes effect.

## Affected users and systems

Readers of `smith-ctx-claude/REFERENCE.md`: agents and people who choose a
permission mode.

## Constraints

- One file of the skill changes; no new file outside this folder.
- Every claim added is taken from the official page, not inferred.

## Open questions

None.

## Out of scope

- The "Available plugin commands" list (`/commit`, `/commit-push-pr`,
  `/clean_gone`) of the same file: it was reported stale because one
  maintainer uninstalled the plugin. The list does not claim these commands
  come with Claude Code or with smith, and which plugins are installed
  differs by reader, so it is not stale for every reader and stays.
- Pull request #330 (`docs/ctx-claude-subagent-delivery`): its text is not at
  `origin/main`, so it is not part of a change cut from there.
- The "default" mode name (the official page now calls it Manual) and the
  rest of the permission-mode list: not reported stale.

## 2026-12-07: verified subagent delivery facts (pull request 330)

Status: proposed on 2026-12-07. Adds to the sections above; it does not
replace them. The out-of-scope entry above on pull request 330 held for the
earlier change only: this section covers that pull request.

### Problem

The "Agent Features" section of `smith-ctx-claude/REFERENCE.md` gave
"Fresh 200k context per subagent" and `run_in_background: true` as the way to
run a subagent in the background, and said nothing on how a subagent's result
reaches the main conversation. The official pages say otherwise: a subagent's
context window is sized by its own model, and a subagent that Claude starts
from the main conversation runs in the background by default, so its report
arrives later as a completion notification. A reader who follows the old text
reports a result that has not arrived, or plans for a fixed window that does
not exist.
`smith-ralph/references/ORCHESTRATION.md` repeats the fixed window, names the
subagent tool "Task" (the official tools reference names it `Agent`), and
reads the worker result straight after spawning.

### Proposed outcome

The section states, for each fact, what the official pages say, with their
addresses and the date they were read. What the pages do not state is marked
as not stated. The background-subagent completion event is listed with the
other system-reminder events. The orchestration page uses the name `Agent`,
drops the fixed window and waits for the completion notification.

### Affected users and systems

Readers of `smith-ctx-claude/REFERENCE.md`, `smith-ctx-claude/SKILL.md` and
`smith-ralph/references/ORCHESTRATION.md`: agents and people who spawn
subagents or orchestrate workers in Claude Code.

### Constraints

- Every fact about Claude Code subagent delivery cites an official page or is
  marked as not stated or unchecked.
- Only the three files named above change.

### Open questions

- Whether to restore the same-repository checkpoint of this thread
  (recorded recommendation: no). Nothing here depends on it.

### Out of scope

- Renaming `Task` to `Agent` in other skill files. Those are
  `smith-design/SKILL.md`, `smith-gh-pr/references/REVIEW-WORKFLOW.md`,
  `smith-ralph/SKILL.md`, `smith-tests/SKILL.md`, `smith-validation/SKILL.md`
  and the eval prompt `smith-ctx-claude/evals/skill-trigger/smith-skills.json`;
  each needs a check of whether the sentence means the subagent tool or the
  task list, and is another change.
- The body of pull request 327, another pull request, which describes a
  shortcoming this change removes.
