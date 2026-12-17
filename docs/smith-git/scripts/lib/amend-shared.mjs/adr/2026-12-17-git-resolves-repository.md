---
status: proposed
date: 2026-12-17
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-17-git-resolves-repository — A guard hands the command's repository options to git

In the context of guards that judge a `git commit --amend` or `git branch -m` against a repository, facing commands that name another repository with `-C`, `--git-dir` or `--work-tree`, the decision is for passing those options, unchanged and in order, to the guard's own read-only git calls, and against resolving the paths inside the guard, to achieve the same repository that the command will act on, accepting that a path git cannot read ends in the question that an unreadable state gets.

**Context.** `amend-shared.mjs` and `branch-rename.mjs` ran their git calls in the session's folder, so a command with `-C «path»` was judged against the wrong repository. Git applies several `-C` options in order, each relative to the one before, reads a relative `--git-dir` after them, and ignores an empty `-C` path.

**Decision drivers.** The guard must judge the repository the command acts on; the rules of path resolution belong to git; a failure must lead to the question, not to silence.

**Considered options.**

- Pass `-C`, `--git-dir` and `--work-tree` to git as given (`repositoryOptions` of `smith-git/scripts/lib/git-command-tokenizer.mjs`). Con: git runs with paths that came from the command; the calls are read-only (`rev-parse`, `branch --points-at`).
- Resolve the paths in the guard and run git in the result. Con: the guard repeats git's rules and can differ from them, for example for a relative `--git-dir`.
- Keep judging the session's folder. Con: the miss stays.

**Decision outcome.** Chosen option: pass the options to git, because git then names the repository by its own rules, and a path that does not exist or is no repository fails in git and takes the existing unverifiable path.

**Consequences.** `branch-rename.mjs` also asks git for the top level (`rev-parse --show-toplevel` with the same options) and runs `gh` there; a `--git-dir` without a work tree has no top level, so the guard asks. `-c` and other global options are not passed on. A `cd «folder» &&` in front of the command and a `GIT_DIR=«path»` assignment are not read.
