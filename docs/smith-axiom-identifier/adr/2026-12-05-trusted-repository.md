---
status: accepted
date: 2026-12-05
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-opus-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-05-trusted-repository — The trusted repository is named, never guessed

In the context of asking GitHub about the commits that changed anchored skills, facing a clone whose remotes may include forks, the decision is for one named trusted repository and against always using the remote named `origin` and a configuration file in the repository, to achieve a role test that a fork's admin cannot pass, accepting that a local run needs a gh default repository.

**Context.** [2026-12-05-signer-role](2026-12-05-signer-role.md) asks GitHub for a signer's role on a repository. Taking the first remote that contains the commit would let a fork remote decide that repository, so the fork's admin would pass the role test.

**Decision drivers.** The repository asked is named, not inferred; a missing name stops the check.

**Considered options.**

- Name the trusted repository: `GITHUB_REPOSITORY` in CI, else the gh default repository; with neither, exit 2. Con: locally, `gh repo set-default` must be run once, or `--signatures` always stops with exit 2.
- Always use the remote named `origin`. Con: in a fork workflow `origin` is often the fork itself, so the wrong repository is asked.
- A configuration file in the repository naming the trusted repository. Con: a fork copies the file and its owner can edit it, close to the ruled-out key list in the repository.

**Decision outcome.** Chosen option: name the trusted repository, `GITHUB_REPOSITORY` in CI, else the gh default repository, because the repository asked is then named, not inferred, and a missing name stops the check with exit 2. The check asks GitHub about that one repository only and never guesses it from remotes.

**Consequences.** The local default is read with `gh repo set-default --view`, whose standard output is empty when no default is set; `gh repo view` is not used, since without a default it picks a repository from the remotes. Without `GITHUB_REPOSITORY` and a gh default, `--signatures` exits 2 and names `gh repo set-default`.
