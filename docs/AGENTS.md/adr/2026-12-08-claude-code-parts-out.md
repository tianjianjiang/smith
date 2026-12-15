---
status: accepted
date: 2026-12-08
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-08-claude-code-parts-out — Claude Code-only parts leave AGENTS.md

In the context of an `AGENTS.md` that every harness reads, pi included, facing sections that speak to Claude Code alone or copy a rule that another skill holds, the decision is for moving the Claude Code-only parts to `smith-ctx-claude` and reducing the Serena section to one pointer, and against keeping them in the shared file, to achieve an always-loaded file that holds only what every harness needs, accepting that a reader under Claude Code finds the moved parts in a file read on demand.

**Context.** [2026-11-28-cut-platform-sections](2026-11-28-cut-platform-sections.md) left "Checkpoint & Reload Prerequisites", "Claude Code Skills Integration" and the Serena preference in place until a decision covered them. Content for one agent lives in that agent's skill. `smith-checkpoint`, `smith-git`, `smith-worktree` and `smith-serena` already hold the rules that three of these sections restate.

**Decision drivers.** Shared content free of single-agent handling; no copy of a rule that a skill holds; a short always-loaded file.

**Considered options.**

- Move the sections to `smith-ctx-claude/REFERENCE.md`, as the text where no other skill holds it and as pointers where one does. Pro: nothing is copied, and the symlink, the catalog and the trigger table already live in that file. Con: the moved text is read on demand.
- Move the sections to the body of `smith-ctx-claude/SKILL.md`. Pro: loaded when the skill triggers. Con: the skill triggers on context management, not on these topics, and a longer body or changed description would need new evals.
- Keep the sections in `AGENTS.md`. Pro: no change. Con: every harness loads Claude Code-only text.

**Decision outcome.** Chosen option: move to `smith-ctx-claude/REFERENCE.md`, because it copies nothing and changes no skill description. "Claude Code Skills Integration", "Checkpoint & Reload Prerequisites", "Guard Hooks", the Skill-tool paragraph of "Skill Loading" and the catalog pointer of "Available Skills" leave `AGENTS.md`. "Serena MCP Integration" becomes one pointer to `smith-serena`, and its Claude Code fact (Claude Code auto-loads `CLAUDE.md`, not a bare `AGENTS.md`) is reached from `smith-ctx-claude/REFERENCE.md` by a pointer to `smith-skills`, which states it.

**Consequences.** `AGENTS.md` is shorter in every session of every harness. `smith-ctx-claude/REFERENCE.md` points to the owning skills for the loading of instruction files, the guard hooks and the checkpoint prerequisites, and restates none of their rules. The `skill-router` sentences, the "Always loaded" line and the "Token budget" line are not part of this decision.
