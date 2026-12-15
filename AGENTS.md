# Smith AI Agent Skills

AI agent skills for development with progressive disclosure.

**Always loaded:** @smith-principles/SKILL.md, @smith-standards/SKILL.md, @smith-guidance/SKILL.md, @smith-ctx/SKILL.md, @smith-axiom-identifier/SKILL.md, @smith-axiom-objective/SKILL.md, @smith-removal/SKILL.md
**Load condition:** Session start (all platforms)
**Token budget:** per-skill <2000 tokens; keep this always-loaded index minimal

## Serena MCP Integration (If Available)

See `@smith-serena/SKILL.md`.

## Core Principles

DRY, KISS, YAGNI, SOLID — defined in @smith-principles/SKILL.md
(force-loaded). Not restated here.

## Skill Loading

**Skills auto-trigger by their frontmatter `description`** — the native Claude
Code mechanism. The `skill-router` UserPromptSubmit hook
(`@smith-ctx-claude/scripts/skill-router.mjs`, table `skill-triggers.json`)
adds advisory candidate skills from your input, where it is registered. It is
not relied on to trigger a skill.

Skills stay loaded once invoked; there is no unload step. See
`@smith-ctx-claude/SKILL.md`.

## Skill Notification

Emit one line per skill invocation, in the message where it shapes your
work: `using @skill-name (reason)`. Group multiple skills on one line. This is
the user's only in-conversation visibility into which skills actually loaded —
do not skip it because the Skill tool already logs the call.

## Proactive Context Management

- **At warning threshold** (Warning 50%, Critical 60%): warn and prepare retention criteria
- **At critical threshold**: recommend a context reset; the reset command is in the agent's own skill

## Semantic Activation

Skills auto-trigger by frontmatter `description`; the skill-router
UserPromptSubmit hook (`@smith-ctx-claude/scripts/skill-router.mjs`, table
`skill-triggers.json`) only adds advisory candidates and is not relied on.
The full human-readable
trigger table lives in `smith-ctx-claude/REFERENCE.md` (keep it in sync with
`skill-triggers.json`). The verify-before-proposing rule for
external-dependency recommendations lives in `@smith-research/SKILL.md`.

## Related

- @smith-principles/SKILL.md - Core principles (DRY, KISS, YAGNI, SOLID)
- @smith-standards/SKILL.md - Universal coding standards
- @smith-guidance/SKILL.md - AI agent behavior patterns
- @smith-ctx/SKILL.md - Context management, proactive recommendations
