---
status: accepted
date: 2026-12-08
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-08-readme-no-counts — No number of skills in README.md

In the context of a README that counts the skills of the repository, facing counts that drift from the folders and differ from one another within the file, the decision is for stating no number of skills anywhere in the README or in the text written about it, and against keeping a count in step by hand, to achieve a README that cannot be wrong about it, accepting that a reader sees the size of the catalog only by reading the table.

**Context.** The README states a count in its overview and another in the heading of the catalog. Skills are added and retired often, and a number cannot be checked by reading the text. The catalog table is checked against the skill folders instead.

**Decision drivers.** A statement that stays true when a skill is added or retired; no figure that readers or agents cannot verify from the text; fewer lines to maintain.

**Considered options.**

- State no number. Pro: nothing to drift. Con: the size of the catalog is not stated.
- State the number and update it with every change. Pro: the size is stated. Con: it drifts again, as the two counts did.

**Decision outcome.** Chosen option: state no number, because the table of skills is the one statement of what exists, and a count adds nothing a reader cannot see in it.

**Consequences.** The overview and the heading of the catalog carry no figure. The same holds for the documents and the pull request text of this change. A check compares the table with the skill folders.
