---
name: smith-bm
description: Basic-Memory, a local notes store with the `bm` command and MCP tools. Use before any Basic-Memory tool call or note write, when choosing the project a note goes to, when installing, upgrading, moving or reindexing it, and when one of its commands fails.
---

# Basic-Memory

**Scope:** Basic-Memory install, tools, project selection and commands
**Prerequisites:** None (standalone reference)

Locators are of Basic-Memory 1.1.0, pinned to its commit.

## Install

- Run the CLI and the MCP server from one install: `uv tool install basic-memory`, 1.0 or later; launch the server with `basic-memory mcp`
- The CLI and the server share one SQLite database, and each runs pending migrations when it first opens it; a build that does not know the database's newest migration fails with `Can't locate revision`
- After upgrading it, restart the MCP server
- Basic-Memory has its own store, markdown files backed by a SQLite index, local-only unless Basic-Memory Cloud is enabled; reach it through its MCP tools, not by path

## Tools

- MCP tools `bm_write`, `bm_read` and `bm_search` (1.0 tool names)
- `bm tool read --json` reports a missing note as the error `NOT_FOUND`
- `bm tool write --overwrite` replaces a note that exists
- A `prepend` or `append` edit inserts before or after the whole note body
- Copy a source into a project folder with a `.txt` suffix (`.md.txt`, `.html.txt`): Basic-Memory treats only `.md` and `.markdown` as notes ([storage.py](https://github.com/basicmachines-co/basic-memory/blob/51036fbadc850dc1686dcb9c22df76885d153201/src/basic_memory/runtime/storage.py#line=42,47)) and writes front matter into a note that lacks it ([batch_indexer.py](https://github.com/basicmachines-co/basic-memory/blob/51036fbadc850dc1686dcb9c22df76885d153201/src/basic_memory/indexing/batch_indexer.py#line=456,469)); hash it after the write

## Project

- One config, `~/.basic-memory/config.json`, holds every project; without `--project «name»` its `default_project` applies
- `BASIC_MEMORY_MCP_PROJECT=«name»` locks MCP, CLI and background sync alike to that project: the resolver applies it before an explicit `--project` ([project_resolver.py](https://github.com/basicmachines-co/basic-memory/blob/51036fbadc850dc1686dcb9c22df76885d153201/src/basic_memory/project_resolver.py#line=52,59))
- With no project configured, the config creates `main` at `BASIC_MEMORY_HOME`, else `~/basic-memory` ([config_models.py](https://github.com/basicmachines-co/basic-memory/blob/51036fbadc850dc1686dcb9c22df76885d153201/src/basic_memory/config_models.py#line=957,961))
- `--project «name»` on a name absent from the config fails with `Project not found: '«name»'` ([project_router.py](https://github.com/basicmachines-co/basic-memory/blob/51036fbadc850dc1686dcb9c22df76885d153201/src/basic_memory/api/v2/routers/project_router.py#line=559,560))

## Commands

- `bm project add «name» [«path»]` adds a project ([project.py](https://github.com/basicmachines-co/basic-memory/blob/51036fbadc850dc1686dcb9c22df76885d153201/src/basic_memory/cli/commands/project.py#line=843,849))
- `bm project move «name» «path»` updates only the configured path; the files stay where they are ([project.py](https://github.com/basicmachines-co/basic-memory/blob/51036fbadc850dc1686dcb9c22df76885d153201/src/basic_memory/cli/commands/project.py#line=1457,1467))
- `bm reindex --full` runs a full project-index run and, with semantic search on, a full re-embed ([db.py](https://github.com/basicmachines-co/basic-memory/blob/51036fbadc850dc1686dcb9c22df76885d153201/src/basic_memory/cli/commands/db.py#line=332,337), [db.py](https://github.com/basicmachines-co/basic-memory/blob/51036fbadc850dc1686dcb9c22df76885d153201/src/basic_memory/cli/commands/db.py#line=343,345))

## Related

- `@smith-serena/SKILL.md`
- `@smith-checkpoint/SKILL.md`
