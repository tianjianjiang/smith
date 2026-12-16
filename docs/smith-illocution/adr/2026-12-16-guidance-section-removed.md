---
status: proposed
date: 2026-12-16
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-16-guidance-section-removed — smith-guidance loses its In-Band Progress section and points nowhere

In the context of the always-loaded `smith-guidance/SKILL.md`, whose section "In-Band Progress" holds only a pointer to the file that moves, facing the choice between a pointer to the new skill and no section, the decision is to remove the section and add no pointer, and against a Related line naming `@smith-illocution/SKILL.md`, to achieve the smallest change and a smaller always-loaded skill, accepting that a session reaches the rules only through the description of `smith-illocution` or through `smith-subagents`.

**Context.** `smith-guidance/SKILL.md` lines 175-177 at `origin/main` daf1a62 read "## In-Band Progress" and "`references/IN-BAND-PROGRESS.md`". The skill is over its 2,000-token budget.

**Decision drivers.** The least change that can be undone; no growth of an always-loaded skill; a skill triggers by its description.

**Considered options.**

- Remove the section (2126 to 2109 tokens, cl100k_base).
- Remove it and add one Related line (2133 tokens).

**Decision outcome.** Chosen option: the first.

**Consequences.** `smith-subagents/SKILL.md` names the new skill in its Prerequisites and Related list. Status stays `proposed` until the owner rules.
