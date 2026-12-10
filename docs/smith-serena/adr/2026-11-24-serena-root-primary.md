---
status: accepted
date: 2026-11-24
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-11-24-serena-root-primary — Serena's root is the primary checkout

In the context of a Serena server that roots itself at the folder a session starts in, facing worktrees that are temporary, the decision is for keeping Serena's root at the primary checkout, never at a worktree, and against supporting a worktree root with a memory link, to achieve project memories that outlive every worktree, accepting that a session started in a worktree must be restarted from the primary checkout.

**Context.** With `--project-from-cwd`, Serena activates the nearest folder holding `.serena/project.yml` or `.git`. A session started in a worktree therefore creates a second Serena project there, with its own empty `.serena/memories/`, and a checkpoint written to it is lost when the worktree is removed. `smith-serena/SKILL.md` "Worktrees and Serena's Root" and `smith-serena/references/HOOKS.md` described that root as a supported case.

**Decision drivers.** A worktree is temporary; project memories are durable; one Serena project per repository.

**Considered options.**

- Root at the primary checkout only; a session started in a worktree restarts from the primary checkout and then enters the worktree. It runs `/smith-checkpoint` first only when the session already holds work worth carrying, or when `link-worktree-memories` warned that the worktree's memories were not linked (they are then worktree-local, and the checkpoint relocates them); it resumes from the Reload block only when a checkpoint was written. Con: one restart.
- Support a worktree root, linking its `.serena/memories` to the primary's with `link-worktree-memories`. Con: a second project and a link whose target is the only copy of the memories; the link is a workaround for the breach, not a design.

**Decision outcome.** Chosen option: root at the primary checkout only, because worktrees are temporary and the memories must not depend on one. `link-worktree-memories` stays as a safety net for the breach and says so, in the skill text and in its message.

**Consequences.** `smith-serena/SKILL.md`, `smith-serena/references/HOOKS.md`, `smith-worktree/SKILL.md`, `README.md` and the message of `smith-serena/scripts/link-worktree-memories.sh` state the rule. `worktree-path-guard` keeps its behaviour, which already assumes a primary root.
