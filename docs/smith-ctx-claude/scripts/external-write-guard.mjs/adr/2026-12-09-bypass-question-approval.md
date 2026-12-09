---
status: accepted
date: 2026-12-09
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-09-bypass-question-approval — Where the host answers by itself, a question records the approval

In the context of the external-write guard under a host that answers dialogs by itself (Claude Code `bypassPermissions`, which Orca's full access sets) or cannot show one, the decision is for denying with a dictated `AskUserQuestion` form and recording the selected label of that question as a one-time approval bound to the exact call and its resolved payload, and for denying with no question in `dontAsk`, and against allowing the call, against matching a keyword and against letting the agent choose the labels, to achieve a yes that the person gives in a dialog the host does not answer, accepting that the agent must make one more call.

**Context.** In `bypassPermissions` the host allows every permission request except `AskUserQuestion`, `ExitPlanMode` and requests marked as needing the user's interaction, so an `ask` of the hook is answered without the person. In `dontAsk` the host denies `AskUserQuestion` even when an allow rule matches it, so a question cannot complete there. A PostToolUse hook on `AskUserQuestion` reads `tool_input` and `tool_response`; the answers carry the selected label. A keyword match on "yes" missed the approval when the agent chose its own labels.

**Decision drivers.** A guard is never bypassed; the approval must be the person's selection; one approval is one approval.

**Considered options.**

- Allow in `bypassPermissions`. Con: the guard is bypassed.
- Deny with no way forward. Con: the agent cannot ever write.
- Deny with a dictated question; record an approval when the selected label equals the dictated one.

**Decision outcome.** Chosen option: the third. The deny reason dictates one `AskUserQuestion` call whose question holds the preview, one `Call:` line with the exact call as JSON and one `Payload:` line with the resolved text parts as JSON (the content of a body file included), and whose options are labelled exactly `Approve once` and `Do not run`. The PostToolUse hook records an approval, keyed by the hash of the call and the payload it parses from those two lines, only when the selected label is `Approve once`. The call retried with the same fields and the same resolved payload proceeds once; a body file that changed after the question needs a new question. Only `bypassPermissions` takes this path; `dontAsk` denies and dictates nothing. When the store cannot be read, a self-answering mode denies with the error named and never asks.

**Consequences.** An approval binds to what the question quoted: a retried call that differs in any field or in the resolved payload is denied again. A `-p` run offers no question tool and the hook input does not say that the run is `-p`, so the host refuses the `ask` there. The hook needs registration as PostToolUse on `AskUserQuestion`, stated in `HOOKS.md`.
