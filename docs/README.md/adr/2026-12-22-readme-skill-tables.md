---
status: accepted
date: 2026-12-22
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-22-readme-skill-tables — Skill tables are written by hand, with paraphrased cells

In the context of skill tables by stage in a README, facing a frontmatter that has no field for a stage and the wish for cells that read well on a front page, the decision is for tables written by hand, with short plain paraphrases of what each skill is and when it activates, and a test of completeness only, and against a generator and against cells copied verbatim from the `description`, to achieve readable tables that still list every skill once, accepting that a change of a `description` is not followed by a failing test.

**Context.** A `SKILL.md` frontmatter holds `name` and `description`; none holds a stage. The front page of [agent-skills](https://github.com/addyosmani/agent-skills) has hand-written tables with a short "what it does" and "use when" cell per skill.

**Decision drivers.** No new tool or file; no field added to every `SKILL.md`; cells short enough to scan; every skill listed once.

**Considered options.**

- Hand-written paraphrases and a completeness test. Pro: readable; no generator. Con: a paraphrase can age.
- A generator with a stage map. Pro: no manual copy. Con: a new tool and file for text that is better shortened.
- Cells copied from the `description`. Pro: exact. Con: some are a hundred words long, and one names retired platforms.

**Decision outcome.** Chosen option: hand-written paraphrases.

**Consequences.** `tests/README.md.sh` fails when a `smith-*` folder is missing or listed twice, a link is not the folder's `SKILL.md`, or a retired skill is listed. The activation rule of a skill stays its own `description`.
