---
status: accepted
date: 2026-12-16
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-16-ask-in-dialog-or-block — A pi guard asks in a dialog that waits, and blocks when none exists

In the context of pi guards whose Claude Code hooks ask the user, facing a harness with `ctx.ui.confirm` and modes without a UI, the decision is for a dialog that waits until it is answered and a block when `ctx.hasUI` is false, and against a timeout and against letting the call run when no dialog exists, to achieve the same confirmation as the Claude Code hook, accepting that an unattended session in a UI mode waits for an answer.

**Context.** Pi's `ctx.ui.confirm` returns `false` on a cancel, and `ctx.hasUI` is false in print and JSON mode and in pi subprocesses. Claude Code's `ask` waits for the person. The external-write guard of pi already blocks without a dialog ([2026-12-09-pi-confirm-dialog](../../../external-write-guard.mjs/adr/2026-12-09-pi-confirm-dialog.md)).

**Decision drivers.** The same confirmation as the hook; a guard that cannot ask never lets the call run; one frame for every guard.

**Considered options.**

- A dialog that waits, a block without a UI. Pro: the hook's behaviour.
- A dialog with a timeout that blocks. Con: a person who is away loses the call without a say.
- Letting the call run without a UI. Con: the guard would check nothing where nobody can answer.

**Decision outcome.** Chosen option: `ctx.ui.confirm` without a timeout, and `block` when `ctx.hasUI` is false, in `smith-ctx-pi/scripts/lib/guard.mjs`.

**Consequences.** An erroring handler or dialog blocks the call and says which guard failed. A session that nobody answers stays at the dialog until someone does.
