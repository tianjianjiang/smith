# Agent Smith

> AI agent skills that follow you everywhere, Mr. Anderson.

## Overview

Smith is a collection of skills for AI-assisted development, following the [agentskills.io specification](https://agentskills.io)[[1]](#ref-1) and [AGENTS.md standard](https://agents.md)[[2]](#ref-2).

**Features**:
- **Progressive disclosure**: Metadata at startup, full content on activation
- **Semantic activation**: Skills load based on task context

## Quick Start

```shell
git clone https://github.com/tianjianjiang/smith.git $HOME/.smith
```

### Link to your project

Claude Code global config:

```shell
ln -sf $HOME/.smith/AGENTS.md $HOME/.claude/CLAUDE.md
```

Or symlink to project root:

```shell
ln -sf $HOME/.smith/AGENTS.md ./AGENTS.md
```

### Claude Code Skills Directory

Symlink smith as Claude Code skills for automatic discovery:

```shell
ln -sf $HOME/.smith $HOME/.claude/skills
```

Claude Code discovers skills and offers them based on task context. All skills use "smith-" prefix to avoid conflicts with built-in commands (`/context`, `/ide`, `/skills`, etc.).

### Hooks (manual registration)

Some scripts in this repo are hooks, NOT self-activating skills — they only
take effect once registered in `$HOME/.claude/settings.json` (see
`@smith-settings/SKILL.md`). With the skills symlink above in place, register
the hooks below. Every hook **fails open** on a parse/tool error unless noted
otherwise — a guard bug never breaks unrelated work — and each ships a
self-check under `tests/`, at the path of its script.

| Hook | Event (matcher) | Script | Blocks / Advisory | Detail |
|---|---|---|---|---|
| `skill-router` | UserPromptSubmit | `smith-ctx-claude/scripts/skill-router.mjs` | Advisory: on a prompt the owner typed, surfaces candidate skills that are not loaded yet | ctx-claude |
| `branch-guard` | PreToolUse (`Edit\|Write\|NotebookEdit`+) | `smith-git/scripts/hooks/branch-guard.mjs` | Blocks edits on the default branch | git |
| `worktree-dirty-guard` | PreToolUse (`EnterWorktree`) | `smith-git/scripts/hooks/worktree-dirty-guard.mjs` | Blocks entering a worktree with uncommitted changes | git |
| `external-write-guard` | PreToolUse (`mcp__.*`, `Bash`) | `smith-ctx-claude/scripts/external-write-guard.mjs` | Puts the external writes it matches (listed in `smith-ctx-claude/references/HOOKS.md`) to the host's confirmation dialog with the payload in it, or denies where the host answers dialogs by itself | ctx-claude |
| `external-write-approval` | PostToolUse (`AskUserQuestion`) | `smith-ctx-claude/scripts/external-write-approval.mjs` | Records the one-time approval of an external write from the label the user selected | ctx-claude |
| `askuserquestion-arity` | PreToolUse (`AskUserQuestion`) | `smith-ctx-claude/scripts/askuserquestion-arity.mjs` | Blocks a multi-question call | ctx-claude |
| `volatile-artifact-guard` | Stop/SubagentStop/SessionEnd | `smith-ctx-claude/scripts/volatile-artifact-guard.mjs` | Advisory: lists files left under volatile paths | ctx-claude |
| `branch-rename-open-pr` | PreToolUse (`Bash`) | `smith-ctx-claude/scripts/branch-rename-open-pr.mjs` | Blocks renaming a branch with an open PR | ctx-claude |
| `branch-name-guard` | PreToolUse (`Bash`, `EnterWorktree`) | `smith-git/scripts/hooks/branch-name-guard.mjs` | Blocks a non-Conventional-Branch-Names create/rename | git |
| `inline-comment-lint` | PreToolUse (`Edit\|Write\|NotebookEdit`) | `smith-standards/scripts/inline-comment-lint.mjs` | Advisory: flags inline comments | standards |
| `coined-shorthand-lint` | PreToolUse (`Edit\|Write\|NotebookEdit`) | `smith-ctx-claude/scripts/coined-shorthand-lint.mjs` | Advisory: flags meaningless coined index codes | ctx-claude |
| `review-orchestration-guard` | PreToolUse (`Agent\|Task`) | `smith-ctx-claude/scripts/review-orchestration-guard.mjs` | Advisory: prefer the toolkit orchestrator | ctx-claude |
| `subagent-contract-guard` | PreToolUse (`Agent\|Task`) | `smith-ctx-claude/scripts/subagent-contract-guard.mjs` | Blocks a subagent spawn missing the read-only contract or its personal-data sentence | ctx-claude |
| `personal-data-guard` | PreToolUse (`*`) | `smith-ctx-claude/scripts/personal-data-guard.mjs` | Blocks any tool call that carries the user's personal data | ctx-claude |
| `skill-read-substitution-guard` | PreToolUse (`Read`) | `smith-ctx-claude/scripts/skill-read-substitution-guard.mjs` | Advisory: Read a SKILL.md → invoke it via Skill instead | ctx-claude |
| `skill-claim-lint` | Stop | `smith-ctx-claude/scripts/skill-claim-lint.mjs` | Blocks, once, the end of a turn whose last message claims a skill of this repository that is not loaded in the session | ctx-claude |
| `skill-load-gate` | PreToolUse (`Bash\|Edit\|Write\|Agent\|Task\|WebFetch\|WebSearch\|ExitPlanMode\|mcp__.*`) | `smith-ctx-claude/scripts/skill-load-gate.mjs` | Blocks a governed action (commit, push, pull-request create — the last two also need `smith-ship`, edit, review or comment, GitHub issue comment, `gh api` call on a comments or reviews path, Slack message, draft or scheduled message, Jira issue create or edit, GitHub issue create or edit, subagent spawn, web fetch or search, `SKILL.md` write, leaving plan mode) while its skill is not loaded | ctx-claude |
| `gh-stack-guard` | PreToolUse (`Bash`) | `smith-ctx-claude/scripts/gh-stack-guard.mjs` | Asks before a hand-rolled stack rebase (`git rebase --onto`, raw-SHA force-push, `.git/gh-stack` edit); advisory on `gh pr create --base` | ctx-claude |
| `rtk-find-symlink-guard` | PreToolUse (`Bash`) | `smith-ctx-claude/scripts/rtk-find-symlink-guard.mjs` | Advisory: `find -L`/`rtk find -L` bug workaround (rtk < 0.46.0) | ctx-claude |
| `post-merge-pull-reminder` | PostToolUse (`Bash`) | `smith-git/scripts/hooks/post-merge-pull-reminder.mjs` | Advisory: ff-only pull the default branch after merge | git |
| `coderabbit-status-check` | PostToolUse (`Bash`) | `smith-ctx-claude/scripts/coderabbit-status-check.mjs` | Advisory: validate CodeRabbit `--agent` output | ctx-claude |
| `skill-lint` | PostToolUse (`Edit\|Write\|mcp__(plugin_serena_)?serena__.*`) | `smith-ctx-claude/scripts/skill-lint.mjs --hook` | After a write to a `SKILL.md`: reports broken frontmatter, a description with no when-to-use clause, an unclosed fence or point-in-time content | ctx-claude |
| `exit-plan-mode-guard` | PreToolUse (`ExitPlanMode`) | `smith-ctx-claude/scripts/exit-plan-mode-guard.mjs` | Blocks `ExitPlanMode` without a prior elaboration turn | ctx-claude |
| `stack-merge-guard` | PreToolUse (`Bash`) | `smith-ctx-claude/scripts/stack-merge-guard.mjs` | Asks before deleting a branch with an open child PR | ctx-claude |
| `amend-shared-commit-guard` | PreToolUse (`Bash`) | `smith-ctx-claude/scripts/amend-shared-commit-guard.mjs` | Asks before amending a commit shared with another branch | ctx-claude |
| `erase-guard` | PreToolUse (`Bash`) | `smith-ctx-claude/scripts/erase-guard.mjs` | Denies a command that erases files (`rm`, `unlink`, `shred`, `find -delete`, `git clean -f`, `git rm -f`, `claude rm` with a discarding flag); names the move into a `mktemp -d` folder or `/usr/bin/trash` | ctx-claude |
| `attribution-model-stamp` | PreToolUse (`Bash`) | `smith-ctx-claude/scripts/attribution-model-stamp.sh` | Refreshes the model-id file for `Assisted-by:` trailers | ctx-claude |
| `attribution-guard` | PreToolUse (`Bash\|mcp__.*`) | `smith-ctx-claude/scripts/attribution-guard.sh` | Blocks a commit, pull-request text or Slack draft the agent writes unless it matches a write signature declared in `smith-style/scripts/attribution-signatures.json` and its text passes the attribution rule | ctx-claude |
| `uv-tool-health-check` | SessionStart (all sources) | `smith-serena/scripts/uv-tool-health-check.sh` | Self-heals a broken `uv tool`-managed venv (e.g. `serena-agent`) | serena |
| `link-worktree-memories` | SessionStart (all sources) | `smith-serena/scripts/link-worktree-memories.sh` | Links the `.serena/memories` of a worktree a session started in to the primary checkout's, a safety net for that breach of Serena's primary-checkout root | serena |
| `worktree-path-guard` | PreToolUse (`mcp__(plugin_serena_)?serena__.*`) | `smith-serena/scripts/worktree-path-guard.mjs` | Blocks a Serena call whose path lands in the checkout Serena is rooted in while the session works in another, names the prefixed path | serena |

**Full detail, known limitations, the complete `settings.json` registration
block, and the manual verification checklist** live with each hook's owning
skill, not here:
- `smith-ctx-claude/references/HOOKS.md` — most hooks above, the registration
  JSON, and the verification steps
- `smith-git/references/HOOKS.md` — `branch-guard`, `worktree-dirty-guard`,
  `branch-name-guard`, `post-merge-pull-reminder`
- `smith-standards/references/HOOKS.md` — `inline-comment-lint`
- `smith-serena/references/HOOKS.md` — `uv-tool-health-check`,
  `link-worktree-memories`, `worktree-path-guard`

`/smith-checkpoint`'s runtime prerequisites (Serena/Basic-Memory availability,
the reload-flag hook, the session-restart marker hook, cloud/fresh-clone
reach) are documented in `smith-checkpoint/SKILL.md` "Runtime prerequisites",
not here.

## Structure

```text
smith/
├── AGENTS.md              # Main entry point (agents.md standard)
├── smith-{skill-name}/
│   └── SKILL.md           # Skill file (agentskills.io standard)
├── .deprecated/           # Retired skills (see its README.md)
└── ...
```

### Skills

| Category | Skills |
|----------|--------|
| **Core** (always loaded) | `smith-principles`, `smith-standards`, `smith-guidance`, `smith-ctx`, `smith-axiom-identifier`, `smith-axiom-objective`, `smith-removal` |
| **Commands** (`/smith-X`) | `smith-ship`, `smith-review`, `smith-preflight`, `smith-checkpoint`, `smith-recon`, `smith-tickets` |
| **Context** | `smith-ctx-claude`, `smith-ctx-pi`, `smith-serena` |
| **Reasoning** | `smith-analysis`, `smith-clarity`, `smith-design`, `smith-validation`, `smith-postmortem`, `smith-dialectic` |
| **Languages** | `smith-python`, `smith-typescript`, `smith-nuxt` |
| **Testing** | `smith-tests`, `smith-playwright`, `smith-mcp-browser`, `smith-maintainability`, `smith-szz` |
| **Workflow** | `smith-mode-plan`, `smith-mode-plan-claude`, `smith-sdlc`, `smith-subagents`, `smith-automation` |
| **Git/GitHub** | `smith-git`, `smith-gh-pr`, `smith-gh-cli`, `smith-style`, `smith-worktree` |
| **Communication** | `smith-slack` |
| **Other** | `smith-prompts`, `smith-xml`, `smith-placeholder`, `smith-tools`, `smith-dev`, `smith-ide`, `smith-research`, `smith-skills`, `smith-settings` |

### SKILL.md Format

Each skill follows [agentskills.io specification](https://agentskills.io/specification)[[1]](#ref-1).
Bodies use plain Markdown (headers, bold labels, bullet lists) — not an XML
tag skeleton — matching Anthropic's own SKILL.md-authoring examples and
OpenAI's current model guidance; see `smith-xml/SKILL.md` for the narrower
case where XML tags still apply (runtime prompts, not SKILL.md bodies):

```yaml
---
name: skill-name        # Must match directory name
description: ...        # What the skill is, then "Use when ..."
---

# Skill Title

**Scope:** What the skill covers
**Prerequisites:** Dependencies

## Section Title

Instructions...

## Related

- `@other/SKILL.md` - Description
```

### Reference Convention

- `@path/SKILL.md` (bare) — Always-loaded skills
- `` `@path/SKILL.md` `` (backticks) — Contextual/on-demand skills

## References

1. <span id="ref-1"></span>[Agent Skills Specification](https://agentskills.io)
2. <span id="ref-2"></span>[AGENTS.md Standard](https://agents.md)

## License

MIT
