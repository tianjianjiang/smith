---
status: proposed
date: 2026-12-09
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-09-pi-confirm-dialog — The pi adapter confirms in ctx.ui.confirm and blocks without a dialog

In the context of the external-write guard for pi, facing a harness with a `tool_call` event that can block and a dialog API but no transcript the guard should read, the decision is for an extension, named by its path in the user-level pi settings, whose handler calls `ctx.ui.confirm` with the core's preview and blocks on no, on a timeout, on a failure and when `ctx.hasUI` is false, and against an approval store, against `ctx.ui.editor` and against a project-local setting, to achieve the same confirmation at the moment of the write as in the Claude Code adapter, accepting that a pi upgrade that renames the `bash` tool leaves a call unmatched.

**Context.** Pi's `tool_call` handler returns `{ block: true, reason }` to stop a call; `ctx.ui.confirm` returns `false` on cancel or timeout; `ctx.hasUI` is false in print and JSON mode. A project-local setting applies only after the project is trusted, so an untrusted project would run without the guard, and pi's discovery loads `*.ts` and `*.js` but not `.mjs`; a path named in the settings loads whatever its suffix. Pi's confirm dialog is answered by a person, so the dictated-question path of [2026-12-09-bypass-question-approval](../../../../smith-ctx-claude/scripts/external-write-guard.mjs/adr/2026-12-09-bypass-question-approval.md) is not needed.

**Decision drivers.** The yes comes from the person at the write; fail closed; no dependency on a Claude Code member.

**Considered options.**

- `ctx.ui.confirm` with the preview as its message. Pro: one yes or no per write.
- `ctx.ui.editor` with the preview. Con: invites edits that the call would not carry.
- A project-local setting. Con: not applied in an untrusted project.
- A copy in pi's extensions folder. Con: a `.mjs` file is not discovered there.

**Decision outcome.** Chosen option: `ctx.ui.confirm` in `smith-ctx-pi/scripts/external-write-guard.mjs`, named by its absolute path. The `fixed in «SHA»` exemption is not used, since pi passes no typed-command check.

**Consequences.** The user names the file in the user-level settings or loads it with `pi -e`; this repository edits no pi configuration. The file keeps its place in the checkout because it imports sibling skill folders. MCP write tools match by their tool part through the core.
