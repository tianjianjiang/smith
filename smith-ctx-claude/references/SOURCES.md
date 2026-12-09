# smith-ctx-claude — sources

Evidence behind rules in `smith-ctx-claude/SKILL.md`.

## Skill listing cap and budget

- Documentation, retrieved 2026-12-10:
  https://code.claude.com/docs/en/skills.md. The frontmatter table says the
  combined `description` and `when_to_use` text is truncated at 1,536
  characters in the skill listing. The section "Skill descriptions are cut short"
  says that when the listing overflows, Claude Code drops
  descriptions starting with the skills invoked least.

## Upstream issues

- Plan mode "clear context and auto-accept" may not fire
  PostToolUse:ExitPlanMode:
  https://github.com/anthropics/claude-code/issues/20397
- Plan mode "clear context" may not fire SessionStart:clear:
  https://github.com/anthropics/claude-code/issues/20900
