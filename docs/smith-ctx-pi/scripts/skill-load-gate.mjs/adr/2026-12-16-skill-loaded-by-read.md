---
status: proposed
date: 2026-12-16
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-16-skill-loaded-by-read — In pi a skill is loaded by a full read of its SKILL.md or a skill command

In the context of the skill-load-gate for pi, facing a harness that loads a skill by reading its `SKILL.md` and has no Skill tool, the decision is for counting a skill as loaded after a full read (no offset, no limit) of its `SKILL.md` with a result that is neither an error nor cut short, or after a `/skill:«name»` command, on the current branch of the session, and against counting the always-loaded skills of another harness and against counting a partial read, to achieve a gate that matches how pi loads skills, accepting that the reading is judged from the session entries, not from what the model remembers.

**Context.** Pi's system prompt tells the model to load a skill by reading its `SKILL.md`; `pi.getCommands()` lists the skills with the path of each file; `ctx.sessionManager.getBranch()` gives the entries of the current branch, in which an assistant `toolCall` of `read` is answered by a `toolResult` with `isError`, and an expanded skill command is a user message that opens with `<skill name="…" location="…">`. The table's `alwaysLoaded` names what Claude Code imports into every session, which pi does not do by itself.

**Decision drivers.** A load that can be shown from the session; no credit for a skim; no credit for a failed read.

**Considered options.**

- Full read or skill command, from the branch entries. Pro: shown by the session.
- Any read of the file. Con: counts a skim of one screen.
- Trust the model's claim. Con: that is what the gate exists to check.

**Decision outcome.** Chosen option: full read or skill command; `alwaysLoaded` is empty in pi. The table `smith-guidance/skill-gate.json` gains an optional `harness.pi` object per rule with its own `tool` and `pathKeys`, which Claude Code ignores.

**Consequences.** A rule that names a Claude Code tool and has no `harness.pi` object matches nothing in pi. The refusal text for pi says to read the whole `SKILL.md`.
