---
status: accepted
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-gone-worktree-by-prefix — Recognise a gone worktree by its folder prefix

In the context of `worktree-path-guard.mjs` naming a corrected path for a call that lies in no live checkout, facing a path into a worktree directory that no longer exists, the decision is to treat a path under `.claude/worktrees/` of Serena's root that lies in no live checkout as a gone worktree and send it to the built-in Edit/Write, and against checking whether the folder exists or is registered, to achieve a block that never names a path that does not exist, accepting that a worktree kept elsewhere is not recognised.

**Context.** The guard lists only worktrees whose directory exists (`smith-git/scripts/lib/serena-root.mjs`), so a gone worktree is absent from the list and its path falls through to the corrected-path branch, which then names a file that does not exist.

**Decision drivers.** No corrected path that does not exist; the least change that can be undone; no new git calls in a hook that fails open.

**Considered options.**

- Prefix test on the path relative to the top of Serena's checkout. Con: a worktree kept elsewhere is not recognised.
- Ask git for registered worktrees and compare. Con: needs the registered-but-gone list that the library discards, so the library changes too.
- Test whether the corrected path exists. Con: a file to be created does not exist yet, so a valid correction would be refused.

**Decision outcome.** Chosen option: the prefix test, because it is the smallest change and leaves the library and every other path untouched. A false positive only sends the model to the built-in tools.

**Consequences.** Worktrees outside `.claude/worktrees/` keep the old behaviour. Moving the worktree folder convention means changing `GONE_WORKTREE_PREFIX` in `smith-serena/scripts/worktree-path-guard.mjs`.
