---
status: proposed
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-cite-wrong-locators — Cite Basic-Memory by name where the line is wrong

In the context of checkpoint documents that locate Basic-Memory 0.22.1 code by line number, facing one locator that points at the wrong code path and four that are correct, the decision is to replace the wrong locator with a symbol and message and to keep the four verified line numbers, and against replacing all five with names, to achieve citations that are true for the release named, accepting that the four kept line numbers go stale when the named release changes.

**Context.** `project_service.py:526` is the "not found in configuration" check in `move_project`; an unknown `--project` name instead fails in `resolve_project_identifier` of `api/v2/routers/project_router.py` with `Project not found: '<name>'`. The lines of the same check in 0.22.1 and 1.0.0 differ (526 and 755), so a line number holds only for the release named.

**Decision drivers.** A citation is true for the release the document names. The change touches only what is wrong.

**Considered options.**

- Replace the wrong locator and keep the four verified lines.
- Replace all five locators with names. Con: the four are correct, and `cli/commands/project.py:991` and `db.py:278-286` are definitions already named in the text.
- Keep all five. Con: one is false.

**Decision outcome.** Chosen option: replace the wrong locator with `resolve_project_identifier` and its message, and keep the four verified lines, because they hold in 0.22.1, the release the documents state.

**Consequences.** A later upgrade of the documented release means re-verifying the four lines.
