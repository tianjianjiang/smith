---
name: smith-ctx-pi
description: Pi coding agent guards and context management. Use when running in pi, or when installing or changing a pi extension that enforces a smith rule.
---

# Pi Context Management

**Prerequisites:** @smith-ctx/SKILL.md

## Always-loaded instructions

- `scripts/always-loaded.mjs` puts `AGENTS.md` and the skills its "Always
  loaded" line names into the system prompt; the details are in
  `references/EXTENSIONS.md`, "always-loaded"

## External writes

- `scripts/external-write-guard.mjs` is a pi extension: its `tool_call`
  handler puts each external write to the user in `ctx.ui.confirm` with
  the payload in the dialog, and blocks the call when the user declines
  or when no dialog exists (`ctx.hasUI` false)
- The rule is `@smith-guidance` "External writes"; the decision of what is
  a write, its payload and its preview come from the neutral core in
  `smith-guidance/scripts/lib/`, shared with the Claude Code adapter
- Install and limits: `references/EXTENSIONS.md`

## Erasing commands

- `scripts/erase-guard.mjs` is a pi extension: its `tool_call` handler
  blocks a `bash` call that erases files, with the reason of the neutral
  core `smith-removal/scripts/lib/erasing-commands.mjs`, in every mode
  (`ctx.hasUI` true or false); it asks nothing
- The rule is `@smith-removal` "Rule"
- Install, load failures and limits: `references/EXTENSIONS.md`

## Heredocs

- A complete heredoc in the `bash` tool runs and cannot wait for input: pi
  passes the command to the shell as one argument and ignores stdin
- `scripts/heredoc-guard.mjs` blocks one that is empty or has no terminator,
  with the reason of `smith-git/scripts/lib/incomplete-heredocs.mjs`
- Evidence and install: `references/EXTENSIONS.md`, "heredoc-guard"

## Git guards

- Six extensions (`branch-guard`, `branch-name-guard`, `branch-rename-open-pr`,
  `stack-merge-guard`, `amend-shared-commit-guard`, `gh-stack-guard`) in
  `scripts/` block or ask, through the frame of `scripts/lib/guard.mjs`; each
  asks in `ctx.ui.confirm` and blocks when no dialog exists
  (`ctx.hasUI` false)
- The rules are `@smith-git`, `@smith-style` and `@smith-gh-pr`; the table of
  cores is in `references/EXTENSIONS.md`, "Git guards"

## Content guards

- `attribution-guard`, `personal-data-guard` and `skill-load-gate` in `scripts/`
  block a call by what it carries or what is loaded; the details are in
  `references/EXTENSIONS.md`, "Content guards"
- The attribution line in pi is `Assisted-by: Pi:«model id»`

## Advisories

- Nine extensions in `scripts/` tell and never block: on a tool result
  (`inline-comment-lint`, `coined-shorthand-lint`, `post-merge-pull-reminder`,
  `coderabbit-status-check`, `skill-lint`, the suggestion of `gh-stack-guard`),
  before a run (`context-warning`) and at its end (`skill-claim-lint`,
  `volatile-artifact-guard`); the details are in `references/EXTENSIONS.md`,
  "Advisories"

## Related

- `@smith-ctx-claude/SKILL.md` - the Claude Code member of this family

## Before You Finish

- The extension is a `*.mjs` file in `scripts/`, which the `pi.extensions`
  pattern of `package.json` matches
- A write is blocked when `ctx.hasUI` is false
- Each extension of this skill names no file of `smith-ctx-claude` and no
  Claude Code folder or variable
