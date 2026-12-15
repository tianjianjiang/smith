---
status: accepted
date: 2026-12-15
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-15-readme-no-tool-list — Delete "Platform Compatibility" from README.md

In the context of a README that sits beside an `AGENTS.md` whose own section "Platform Compatibility" is deleted ([2026-12-08-cut-platform-compat](../../AGENTS.md/adr/2026-12-08-cut-platform-compat.md)), facing a README section that lists some tools by how they read an instruction file, among them two that the repository no longer supports, the decision is for deleting the section and the references that only it cited, and against updating the list, to achieve a README that names only harnesses the repository supports, accepting that the tool list is gone from the repository.

**Context.** The README section lists tools of several vendors with their configuration paths. The repository supports Claude Code and, with `smith-ctx-pi`, pi. Kiro and Cursor are retired ([2026-11-28-drop-cursor-kiro](../../.deprecated/adr/2026-11-28-drop-cursor-kiro.md)). The README states no tool count ([2026-12-08-readme-no-counts](2026-12-08-readme-no-counts.md)).

**Decision drivers.** Consistency with the `AGENTS.md` decision; no list of tools the repository does not support; no external reference that nothing else in the README cites.

**Considered options.**

- Delete the section and the references that only it cited. Pro: no stale list; consistent with `AGENTS.md`. Con: the tool list is gone.
- Remove only Kiro and Cursor and keep the rest. Pro: keeps the list. Con: the remaining entries are unsupported tools and age the same way.

**Decision outcome.** Chosen option: delete the section and its references, because the repository supports two harnesses and the section describes others.

**Consequences.** The README cites two references, the Agent Skills specification and the AGENTS.md standard, renumbered 1 and 2. A later decision can restore a list for supported harnesses.
