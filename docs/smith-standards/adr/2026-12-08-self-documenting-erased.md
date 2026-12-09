---
status: accepted
date: 2026-12-08
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-08-self-documenting-erased — The self-documenting line is erased

In the context of the always-loaded `smith-standards/SKILL.md`, facing the line "Code must be self-documenting through clear naming, structure, and extraction of well-named functions", the decision is for erasing it and against keeping it, to achieve one statement of the comment rule instead of two, accepting that the closing checklist keeps its own line on comments.

**Context.** The line repeats what the ban on inline comments and its replacement by naming and extraction already say, in a section loaded at the start of every session.

**Decision drivers.** One rule, said once; fewer tokens in an always-loaded file.

**Considered options.**

- Keep the line. Pro: states the goal. Con: a second statement of the comment rule.
- Erase the line. Pro: one statement. Con: none found.

**Decision outcome.** Chosen option: erase. The line is already absent at `origin/main`; the advisory reminder of `smith-standards/scripts/inline-comment-lint.mjs` no longer carries it either.

**Consequences.** No change to a file is needed for this decision; the record keeps the reason.
