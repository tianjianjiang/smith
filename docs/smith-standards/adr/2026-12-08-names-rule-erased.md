---
status: accepted
date: 2026-12-08
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-08-names-rule-erased — The naming line of File Format is erased

In the context of the always-loaded `smith-standards/SKILL.md`, facing the line "Names follow the naming conventions of their language and state what the named thing holds or does" under "File Format", the decision is for erasing it whole and against keeping it, to achieve a standards file without a rule that no check and no other rule of the file depends on, accepting that naming guidance lives only where other skills state it.

**Context.** The line sits under "File Format", though a name is not a format, and no hook or test checks it.

**Decision drivers.** Rules are erased when they do not belong, not forced into a category; fewer tokens in an always-loaded file.

**Considered options.**

- Keep the line. Pro: states what a name holds. Con: misplaced and unchecked.
- Move the line to another section. Pro: keeps the guidance. Con: still unchecked.
- Erase the line. Pro: smaller file. Con: the guidance is gone from this skill.

**Decision outcome.** Chosen option: erase. The test case "descriptive names only" of `tests/smith-ctx-claude/scripts/coined-shorthand-lint.sh` is test data of another hook, not this rule, and stays.

**Consequences.** `smith-standards/SKILL.md` "File Format" keeps its two other lines; the 2026-12-07 sections of `docs/smith-standards/` that name the line are marked as superseded.
