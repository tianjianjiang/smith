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
