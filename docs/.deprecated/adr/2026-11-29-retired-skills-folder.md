---
status: accepted
date: 2026-11-29
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-11-29-retired-skills-folder — Retired skills move to .deprecated

In the context of retiring a skill, facing the choice between erasing it, leaving it in place and moving it, the decision is for moving it whole by `git mv` to `.deprecated/«name»/` at the repository root, with one row in `.deprecated/README.md` giving the date, the reason and the replacement, and against erasing or keeping it live, to achieve a retirement that history and a plain move can undo, accepting one more folder at the root.

**Context.** Neither Claude Code nor pi loads a skill from a folder whose name starts with a dot.

**Decision drivers.** Every operation must be undoable; a retired skill must not load.

**Considered options.**

- Move to `.deprecated/«name»/`. Pro: undoable, not loaded. Con: a folder at the root.
- Erase the skill. Pro: no leftover. Con: not undoable outside history.
- Leave it live with a notice. Pro: no move. Con: it still loads.

**Decision outcome.** Chosen option: move to `.deprecated/«name»/`, because it is undoable and loads nowhere. The skill-trigger eval file of a retired skill moves with it to `.deprecated/«name»/skill-trigger.json`.

**Consequences.** A live file may not point to a skill under `.deprecated/`; dated records that name a retired skill stay as written.
