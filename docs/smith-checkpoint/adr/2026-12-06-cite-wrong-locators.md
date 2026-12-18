---
status: accepted
date: 2026-12-08
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-cite-wrong-locators — Cite Basic-Memory by name where the line is wrong

In the context of checkpoint documents that locate Basic-Memory code by line number, facing one locator that points at the wrong code path and four that are correct for a named release, the decision is to replace the wrong locator with a symbol and message and to give the four as commit-pinned URLs of Basic-Memory 1.1.0 (checked 2026-12-18), and against replacing all five with names, to achieve citations that are true for the release named, accepting that the four line selectors go stale when the named release changes.

**Context.** `project_service.py:526` of Basic-Memory 0.22.1 is the "not found in configuration" check in `move_project`; an unknown `--project` name instead fails in `resolve_project_identifier` of `api/v2/routers/project_router.py` with `Project not found: '<name>'`, at [project_router.py#line=559,560](https://github.com/basicmachines-co/basic-memory/blob/51036fbadc850dc1686dcb9c22df76885d153201/src/basic_memory/api/v2/routers/project_router.py#line=559,560) in 1.1.0. The line of the same check differs between releases (526 in 0.22.1, 755 in 1.0.0), so a line number holds only for the release named. In 1.1.0 the four other locators are the environment constraint before an explicit project, [project_resolver.py#line=52,59](https://github.com/basicmachines-co/basic-memory/blob/51036fbadc850dc1686dcb9c22df76885d153201/src/basic_memory/project_resolver.py#line=52,59); `main` created from `BASIC_MEMORY_HOME` or `~/basic-memory` when no project exists, [config_models.py#line=957,961](https://github.com/basicmachines-co/basic-memory/blob/51036fbadc850dc1686dcb9c22df76885d153201/src/basic_memory/config_models.py#line=957,961); `move` updating only the configured path, [project.py#line=1457,1467](https://github.com/basicmachines-co/basic-memory/blob/51036fbadc850dc1686dcb9c22df76885d153201/src/basic_memory/cli/commands/project.py#line=1457,1467); and `reindex --full`, now a full project-index run plus a full re-embed when semantic search is on, [db.py#line=332,337](https://github.com/basicmachines-co/basic-memory/blob/51036fbadc850dc1686dcb9c22df76885d153201/src/basic_memory/cli/commands/db.py#line=332,337) and [db.py#line=343,345](https://github.com/basicmachines-co/basic-memory/blob/51036fbadc850dc1686dcb9c22df76885d153201/src/basic_memory/cli/commands/db.py#line=343,345).

**Decision drivers.** A citation is true for the release the document names. The change touches only what is wrong or has moved.

**Considered options.**

- Replace the wrong locator and keep the four lines, updated to the named release.
- Replace all five locators with names. Con: the four are correct, and `move_project` and `reindex` are definitions already named in the text.
- Keep all five. Con: one is false.

**Decision outcome.** Chosen option: replace the wrong locator with `resolve_project_identifier` and its message, and keep the four lines as commit-pinned URLs, because they hold in 1.1.0, the release the documents state.

**Consequences.** A later upgrade of the documented release means re-verifying the four lines.
