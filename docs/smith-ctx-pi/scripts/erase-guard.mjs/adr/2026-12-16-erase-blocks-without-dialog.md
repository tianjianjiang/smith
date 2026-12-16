---
status: proposed
date: 2026-12-16
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-16-erase-blocks-without-dialog — The pi erase-guard blocks and never asks

In the context of the erase-guard for pi, facing a harness that has a confirmation dialog, the decision is for a block with the core's reason in every mode, and against a dialog that lets the person approve the erase, to achieve the same denial as the Claude Code hook, accepting that a person who wants the erase runs it themselves.

**Context.** The Claude Code hook denies and never asks ([HOOKS.md](../../../../../smith-ctx-claude/references/HOOKS.md), "erase-guard"); `smith-removal/SKILL.md` makes undoable operations the rule and names the move or the Trash as the way. Pi's `tool_call` can block with a reason that the agent reads and acts on.

**Decision drivers.** The same verdict in both harnesses; a reason the agent can act on; no dependence on a dialog.

**Considered options.**

- Block with the reason. Pro: the agent moves the file instead; works without a UI.
- A `ctx.ui.confirm` per erase. Con: invites a yes to an erase that the rule replaces by a move.

**Decision outcome.** Chosen option: `{ block: true, reason }` with the core's reason in every mode, plus one `ctx.ui.notify` line when a UI exists.

**Consequences.** Print and JSON mode behave as the interactive modes. An erase that is really wanted is run by the person outside the agent.
