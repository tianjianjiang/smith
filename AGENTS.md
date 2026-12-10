# Smith AI Agent Skills

AI agent skills for development with progressive disclosure.

**Always loaded:** @smith-principles/SKILL.md, @smith-standards/SKILL.md, @smith-guidance/SKILL.md, @smith-ctx/SKILL.md, @smith-axiom-identifier/SKILL.md, @smith-axiom-objective/SKILL.md, @smith-removal/SKILL.md
**Load condition:** Session start (all platforms)
**Token budget:** per-skill <2000 tokens; keep this always-loaded index minimal

## Claude Code Skills Integration

**Symlink for skill discovery:**
```shell
ln -sf $HOME/.smith $HOME/.claude/skills
```

All skills use "smith-" prefix to avoid conflicts with Claude Code built-in commands (`/context`, `/ide`, `/skills`, etc.).

## Serena MCP Integration (If Available)

When Serena MCP is available, prefer Serena tools for file I/O and semantic
edits, and use Serena project memories for durable cross-session context.
See `@smith-serena/SKILL.md` for tool-preference and memory-sync rules.

**Loading protocol** (self-contained — no external memory required):
- On entry, read each workspace `AGENTS.md` / `CLAUDE.md`. Claude Code
  auto-loads `CLAUDE.md` (not a bare `AGENTS.md`) — see `@smith-skills/SKILL.md`.
- Load applicable smith skills via the Semantic Activation triggers below.

## Checkpoint & Reload Prerequisites

`/smith-checkpoint` (`@smith-checkpoint/SKILL.md`) captures durable state to two
backends and ends with a Reload block. Its dependencies:
- **MCP servers**: Serena (`write_memory`/`read_memory`) and Basic-Memory
  (`bm_write`) — both **local-only** by default (Serena memories gitignored;
  Basic-Memory local SQLite unless cloud enabled).
- **Reload flag**: the memory-restore directive is injected as context on the next
  `/clear` only if the SessionStart:clear hook is registered
  (`smith-ctx-claude/scripts/on-session-clear.sh` — the scripts live in
  `smith-ctx-claude/scripts/`, documented by `smith-mode-plan-claude`).
  A restore is NOT guaranteed; the full conditions and outcomes are in
  `smith-mode-plan-claude/references/HOOKS.md` "Checkpoint memory-restore flag".
  Otherwise resume manually via the Reload block's `/smith-recon "resume …"` line.
- **Cloud/fresh-clone runs** (`/schedule`, `/code-review ultra`, web) see none of the
  local backends — only committed git/PR state.

## Core Principles

DRY, KISS, YAGNI, SOLID — defined in @smith-principles/SKILL.md
(force-loaded). Not restated here.

## Skill Loading

**Skills auto-trigger by their frontmatter `description`** — the native Claude
Code mechanism. The `skill-router` UserPromptSubmit hook
(`@smith-ctx-claude/scripts/skill-router.mjs`, table `skill-triggers.json`)
adds advisory candidate skills from your input, where it is registered. It is
not relied on to trigger a skill.

**When a trigger fires, invoke the skill via the Skill tool** — that loads its
SKILL.md for you. Read a SKILL.md by hand only to quote or edit it, never as a
substitute for invoking.

Skills stay loaded once invoked; there is no unload step. See
`@smith-ctx-claude/SKILL.md`.

## Guard Hooks

Two PreToolUse guards ship alongside the router (registered user-globally in
`~/.claude/settings.json`; registration snippets in README.md "Hooks"):
`branch-guard` blocks file edits while a repo is on its default branch —
create the dedicated branch/worktree BEFORE the first edit (rule in
`@smith-git/SKILL.md`; per-repo opt-out `.claude/branch-guard.disabled`);
`worktree-dirty-guard` blocks `EnterWorktree` on a dirty checkout because
uncommitted changes never carry into a new worktree (details in
`@smith-worktree/SKILL.md`).

## Skill Notification

Emit one line per skill invocation, in the message where it shapes your
work: `using @skill-name (reason)`. Group multiple skills on one line. This is
the user's only in-conversation visibility into which skills actually loaded —
do not skip it because the Skill tool already logs the call.

## Proactive Context Management

- **At warning threshold** (Warning 50%, Critical 60%): warn and prepare retention criteria
- **At critical threshold**: recommend a context reset; the reset command is in the agent's own skill

## Available Skills

The live skill list is injected by the harness every session. Full curated
catalog (categorized, with descriptions) lives in
`smith-ctx-claude/REFERENCE.md`.

## Semantic Activation

Skills auto-trigger by frontmatter `description`; the skill-router
UserPromptSubmit hook (`@smith-ctx-claude/scripts/skill-router.mjs`, table
`skill-triggers.json`) only adds advisory candidates and is not relied on.
The full human-readable
trigger table lives in `smith-ctx-claude/REFERENCE.md` (keep it in sync with
`skill-triggers.json`). The verify-before-proposing rule for
external-dependency recommendations lives in `@smith-research/SKILL.md`.

## Platform Compatibility

**Native AGENTS.md**: Claude Code, OpenAI Codex, Amp, Jules
**Config required**: Gemini CLI, Aider

## Related

- @smith-principles/SKILL.md - Core principles (DRY, KISS, YAGNI, SOLID)
- @smith-standards/SKILL.md - Universal coding standards
- @smith-guidance/SKILL.md - AI agent behavior patterns
- @smith-ctx/SKILL.md - Context management, proactive recommendations
