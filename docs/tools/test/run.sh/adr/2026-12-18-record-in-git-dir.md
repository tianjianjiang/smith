---
status: proposed
date: 2026-12-18
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-18-record-in-git-dir — the full-run record is a file in the git directory of the checkout

In the context of `tools/test/run.sh` leaving evidence of a full run for `/smith-preflight`, facing the need for a place that is outside the working tree, outside any tracked file and per checkout, the decision is to write the record to the file `smith-test-run` in the checkout's own git directory (`git rev-parse --absolute-git-dir`), and against a file in the working tree, a file in a home folder and a git configuration key, to achieve a record that no commit carries and that a linked worktree does not share, accepting that deleting the checkout deletes the record.

**Context.** The probe must see only a run made in the checkout being shipped; a CI run on another system and a run in another worktree must not count.

**Decision drivers.** Not committable; per worktree; no global configuration; readable by a plain `git` call.

**Considered options.**

- The git directory. Pro: untracked by construction, one per linked worktree. Con: lost with the checkout.
- An ignored file in the working tree. Pro: easy to find. Con: depends on an ignore rule, and `git add -f` can commit it.
- A file in a home folder. Pro: survives the checkout. Con: shared by checkouts, so it cannot tell worktrees apart.

**Decision outcome.** Chosen option: the git directory, because it is the only place that is per checkout and cannot enter a commit.

**Consequences.** The writer and the probe both resolve the folder with `git rev-parse --absolute-git-dir`. The file is replaced in one step (a temporary file in the same folder, then a move).
