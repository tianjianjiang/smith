---
status: accepted
date: 2026-12-17
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-opus-4-6"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-17-handoff-prechecks-home — Browser hand-off pre-checks and during-hand-off discipline live in smith-mcp-browser

In the context of a browser hand-off where the MCP server had no live connection and the user solved the challenge in a window the agent could not verify, facing the choice of where the pre-check and during-hand-off rules live, the decision is to place them in `smith-mcp-browser/SKILL.md` "Interactive Login" section, and against `smith-subagents/SKILL.md`, to keep browser hand-off rules in the skill that owns the hand-off protocol, accepting that a delegate must load this skill before browser calls.

**Context.** `smith-mcp-browser/SKILL.md:244-289` already owns the "Interactive Login: Hand Off, Don't Guess" protocol. The pre-check and during-hand-off rules apply to any thread doing a hand-off, not only after a delegation.

**Decision drivers.** Single concern per skill; the hand-off protocol already lives here; adding browser-specific text to `smith-subagents` would mix concerns.

**Considered options.**

- `smith-mcp-browser/SKILL.md` "Interactive Login" section (chosen).
- `smith-subagents/SKILL.md` as browser-specific delegation rules (mixes concerns; names a tool in a general skill).

**Decision outcome.** Chosen option: the first.

**Consequences.** A delegate that uses browser MCP tools loads `smith-mcp-browser` and inherits these rules.
