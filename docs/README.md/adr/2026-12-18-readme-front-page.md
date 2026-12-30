---
status: accepted
date: 2026-12-18
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-18-readme-front-page — The README is a front page in a fixed outline

In the context of a README that lists the repository without presenting it, facing a reader who needs a first command, a first install and a way to tell that it worked, the decision is for a front page in the order commands, quick start per harness with a smoke test, lifecycle diagram, skill tables by stage with when each activates, what each guard blocks and does not, harness support with its limits, troubleshooting, comparison and principles, and against keeping the catalog by topic and the hook table in the README, to achieve a page from which a reader can install, check and act, accepting that the page is longer and has more parts to keep true.

**Context.** The README of 2026-12-15 is consistent with the repository but is a reference list. The front pages of comparable skill collections open with a command table, give an install per tool and group their skills by lifecycle stage ([agent-skills](https://github.com/addyosmani/agent-skills)).

**Decision drivers.** A reader reaches a working install in one section; each claim about a guard states its limit; no part of the page repeats what a skill owns; the page stays under the earlier decisions of no counts ([2026-12-08-readme-no-counts](2026-12-08-readme-no-counts.md)) and no tool list ([2026-12-15-readme-no-tool-list](2026-12-15-readme-no-tool-list.md)).

**Considered options.**

- The outline above. Pro: each part answers one question of a new reader. Con: more parts to keep true.
- Keep the catalog by topic and add a command table. Pro: smaller change. Con: still says nothing of when a skill activates or what a guard misses.

**Decision outcome.** Chosen option: the outline above, with no hand-written table of contents (GitHub builds the outline), no emoji in headings, a text alternative for every image, and no folder that a checkout keeps to itself.

**Consequences.** `tests/README.md.sh` checks the parts that can be checked. The harness table is the list of supported harnesses that [2026-12-15-readme-no-tool-list](2026-12-15-readme-no-tool-list.md) left room for.
