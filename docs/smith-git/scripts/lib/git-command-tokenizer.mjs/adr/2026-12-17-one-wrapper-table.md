---
status: proposed
date: 2026-12-17
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-17-one-wrapper-table — The shared tokenizer holds the one table of wrappers that guards look through

In the context of guards that must see `git` or `gh` behind a wrapper such as `timeout 30 git rebase --onto …`, facing a shared tokenizer that looks through `env`, `nice`, `nohup`, `sudo`, `command`, `time` and shells but not `timeout` or `exec`, the decision is for adding `timeout`, `gtimeout` and `exec` to the wrapper table of `smith-git/scripts/lib/git-command-tokenizer.mjs`, and against a wrapper list in each guard, to achieve one place that says which wrappers are looked through, accepting that every file that imports `unwrappedCommandSegments` now sees the command behind these two wrappers.

**Context.** `amend-shared.mjs`, `branch-rename.mjs` and `gh-stack.mjs` each judge a git or gh command, and each missed it behind `timeout`. `smith-guidance/scripts/lib/external-write.mjs` already had its own table with `timeout` and `exec`, so two tables held the same information.

**Decision drivers.** A fix in the shared reader reaches both adapters of each guard; one table instead of one per guard (DRY); nothing a guard catches today may stop being caught.

**Considered options.**

- Add the wrappers to the shared table. Con: the other importers of the reader read more commands than before.
- Add a wrapper list to each of the three guards. Con: three more copies of the same information.
- Move the table of `external-write.mjs` into the tokenizer whole. Con: `builtin`, `noglob` and `rtk` would then be looked through by every importer as well, which this change does not need.

**Decision outcome.** Chosen option: add `timeout`, `gtimeout` and `exec` to the shared table, because it serves all three guards with the least change to the other importers.

**Consequences.** The tests of each importer pass unchanged (`plan.md` lists them). `external-write.mjs` keeps `builtin`, `noglob` and `rtk` in its own table, because the shared table does not look through them, and drops `timeout` and `exec`. `xargs`, `setsid` and `stdbuf` stay unseen.
