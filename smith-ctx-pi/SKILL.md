---
name: smith-ctx-pi
description: Pi coding agent guards and context management. Use when running in pi, or when installing or changing a pi extension that enforces a smith rule.
---

# Pi Context Management

**Prerequisites:** @smith-ctx/SKILL.md

## External writes

- `scripts/external-write-guard.mjs` is a pi extension: its `tool_call`
  handler puts each external write to the user in `ctx.ui.confirm` with
  the payload in the dialog, and blocks the call when the user declines
  or when no dialog exists (`ctx.hasUI` false)
- The rule is `@smith-guidance` "External writes"; the decision of what is
  a write, its payload and its preview come from the neutral core in
  `smith-guidance/scripts/lib/`, shared with the Claude Code adapter
- Install and limits: `references/EXTENSIONS.md`

## Related

- `@smith-ctx-claude/SKILL.md` - the Claude Code member of this family

## Before You Finish

- The extension is named in a form pi loads: an absolute path in the
  `extensions` setting, or `pi -e`
- A write is blocked when `ctx.hasUI` is false
