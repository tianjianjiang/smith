---
status: proposed
date: 2026-12-10
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-10-mcp-tool-part — An MCP write tool is recognised by its tool part

In the context of the external-write guard facing MCP servers that the user names, the decision is for matching a known write tool by the part after the server name in `mcp__«server»__«tool»` and keying the declared signatures by that part, and against matching the full plugin names only and against a list of server names, to achieve that a write behind a differently named server gets a dialog, accepting that an unrelated server with the same tool name also gets one.

**Context.** Claude Code names a plugin server's tools `mcp__plugin_«plugin»_«server»__«tool»`, a user-added server `mcp__«server»__«tool»`, and pi names every MCP tool `mcp__«server»__«tool»` after the server name in its configuration (pi's MCP documentation). The guard listed the full plugin names, so a write through any other server name was not recognised and ran without a dialog.

**Decision drivers.** A call may gain a dialog and never lose one; one list for both adapters; change least.

**Considered options.**

- Keep the full plugin names and document the limit. Con: a write runs unseen.
- List server names. Con: the user chooses them.
- Match the tool part.

**Decision outcome.** Chosen option: the tool part. The patterns and the keys of `smith-guidance/scripts/lib/write-signatures.mjs` hold the tool part; `toolPart` extracts it, and a name without the `mcp__«server»__«tool»` form is never an MCP write.

**Consequences.** Both adapters gain the match through the core. A server that is not Slack, Jira or Notion but has a tool named like one of these writes gets a dialog too.
