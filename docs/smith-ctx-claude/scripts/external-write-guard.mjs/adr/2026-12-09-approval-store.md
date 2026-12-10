---
status: proposed
date: 2026-12-09
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-09-approval-store — Approvals live in the OS temp folder, one folder per session

In the context of the one-time approval of [2026-12-09-bypass-question-approval](2026-12-09-bypass-question-approval.md), facing the need to carry an approval from a PostToolUse hook to the next PreToolUse hook call, the decision is for one file per approval under the OS temp folder in a folder named after the session, consumed by renaming it, and against a file in the repository, a profile folder or a database, to achieve a store that needs no configuration and cannot be used by another session, accepting that a reboot drops open approvals.

**Context.** Hooks run as separate processes. An approval is short-lived and holds no payload, only a hash.

**Decision drivers.** Change least; no erasing command; temp files use the OS default path; two hooks must not both consume one approval.

**Considered options.**

- A file in a profile or plans folder. Con: ties the core to one harness.
- A folder under the OS temp folder, one file per approval, renamed on use.

**Decision outcome.** Chosen option: the second. The folder is `smith-external-write-approvals` under the OS temp folder, then the session id (reduced to a hash when it holds characters outside letters, digits and hyphens), created with mode 0700; a file is named after the call hash. Consuming renames the file to the same name with `.used`; the rename is atomic, so one consumer wins.

**Consequences.** A second session never matches. Used files stay until the OS clears the temp folder; nothing erases them.
