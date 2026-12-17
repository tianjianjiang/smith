---
status: accepted
date: 2026-12-16
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-16-gh-api-pr-text-deny — A `gh api` write of pull request text is denied with the declared command

In the context of the external-write guard asking about a `gh api` write of pull request text while the repository declares `gh` commands for the same text, facing an approval for a route that the attribution guard already refuses, the decision is for denying such a call at once, in the shared core and so in both adapters, with a reason that names the declared command, and against keeping the dialog and against denying only in the Claude Code hook, to achieve one answer per call in every harness, accepting that a call for which no command is declared keeps asking.

**Context.** The commands are declared in `smith-style/scripts/attribution-signatures.json`. The core is `smith-guidance/scripts/lib/` ([2026-12-09-neutral-core-home](2026-12-09-neutral-core-home.md)); the dialog and the approval are [2026-12-09-host-dialog-confirms](2026-12-09-host-dialog-confirms.md) and [2026-12-09-approval-store](2026-12-09-approval-store.md).

**Decision drivers.** One decision for every harness; the reason tells the agent the way forward; change least where no command is declared.

**Considered options.**

- Keep asking and show the payload. Con: the person approves a route the repository declares wrong.
- Deny in the Claude Code adapter only. Con: pi would still ask.
- Deny in the core's result and let each adapter refuse it.

**Decision outcome.** Chosen option: the third. The core marks a `gh api` call of a REST endpoint or GraphQL mutation with a declared command as denied and names that command; each adapter refuses it before any dialog, mode or approval check. A call with no declared command (a delete, an edit by comment or review id, a comment or review update or delete mutation, a mutation mixing both kinds, a GraphQL source the guard cannot read, a comment on a commit) keeps asking.

**Consequences.** A pull request created, edited or merged through `gh api` was not seen by this guard and is now refused. `PATCH issues/«n»` is refused although it may edit an issue; the reason says that no command is declared for an issue. GraphQL pull request mutations that the guard cannot read in full now ask, where `origin/main` was silent.
