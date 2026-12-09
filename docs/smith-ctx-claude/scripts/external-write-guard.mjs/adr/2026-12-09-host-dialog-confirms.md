---
status: accepted
date: 2026-12-09
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-09-host-dialog-confirms — The host's own dialog takes the yes

In the context of the external-write guard, facing sessions whose transcript carries no `origin` on a typed turn and in which other agents' mail looks like typed text, the decision is for taking the yes in the host's own confirmation dialog at the moment of the write, with the payload preview in the dialog, and against reading the transcript for a user reply, to achieve a check that does not depend on undocumented transcript fields or on one harness, accepting that the dialog is only as visible as the host makes it.

**Context.** `smith-ctx-claude/scripts/lib/write-preview.mjs` counted a reply only for a user turn with `origin.kind` `human`, or a non-error `AskUserQuestion` result, after an assistant message that showed every payload part. The rule it enforced is the threat model of the guard: a write made before the person confirmed. A hook that returns `ask` makes Claude Code send a permission request whose reason is the hook's reason, shown to the user before the tool runs; the host's allow runs the tool and its deny returns without running it. The same holds in the Orca chat, which shows the reason on its approval card.

**Decision drivers.** The yes must come from the person and from nobody else; the check must hold over every harness; use documented host behaviour.

**Considered options.**

- Keep reading the transcript and trust a turn without `origin`. Con: a worker's mail is then a yes.
- Keep reading the transcript and refuse a turn without `origin`. Con: every write is denied in stream-json sessions.
- Take the yes in the host's dialog. Pro: the person answers at the write, on the payload shown there.

**Decision outcome.** Chosen option: the host's dialog. The guard returns `ask` with the preview as the reason. Chesterton's fence for the retired rules: the reply rules (an `origin` of `human`, no `isMeta`, compaction summaries or sidechain events, a timestamp) kept another agent's message or a command echo from counting as a yes; the preview-file rules (mtime and ctime no later than the reply, no symbolic link, absolute path on a line saying `preview`) kept a file from changing after the reply; the leaf rules (a target counts only with content, a verdict matches in any case, a word does not match inside a longer word) kept a payload part from being covered by unrelated text. With the dialog no message is read as a yes, the preview is built from the call at the moment of the write, and the person sees the call itself, so none of the three situations can arise. The one use of a reply that remains, the `/smith-ship` or `/smith-review` command typed by a human, is decided in [2026-12-09-ship-review-exemption](2026-12-09-ship-review-exemption.md).

**Consequences.** The deny that taught the agent to show parts in chat is gone. A host that answers dialogs by itself is handled by [2026-12-09-bypass-question-approval](2026-12-09-bypass-question-approval.md). The preview functions and the transcript reply functions of `write-preview.mjs` are removed.
