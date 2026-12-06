---
status: proposed
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-no-registry-prune — No hook prunes worktree entries from Serena's registry

In the context of Serena registering every project it activates, facing worktree roots that [2026-11-24-serena-root-primary](2026-11-24-serena-root-primary.md) treats as a breach, the decision is against adding a hook that prunes dead worktree entries from Serena's project registry, to achieve no new hook or script for a case the design does not support, accepting that an entry registered by a breach stays until Serena's own configuration is edited.

**Context.** A session started in a worktree activates it as a project, and Serena keeps the entry after the worktree is removed. An earlier branch for a prune script never reached `origin/main`; `smith-serena/scripts/` holds no such script.

**Decision drivers.** One Serena project per repository; least new machinery; a hook cannot call an MCP tool.

**Considered options.**

- No prune hook; the breach is recovered from by a restart at the primary checkout. Con: dead entries from past breaches persist.
- A SessionStart hook that edits Serena's registry file. Con: it writes a file owned by another tool and keeps a case alive that the design says must not occur.

**Decision outcome.** Chosen option: no prune hook, because the design registers no worktree as a supported project, so there is nothing to keep tidy.

**Consequences.** `smith-serena/scripts/` gains no script. If a later decision supports a worktree root again, this record is superseded.
