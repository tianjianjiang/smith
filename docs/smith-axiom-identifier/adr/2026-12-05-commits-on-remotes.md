---
status: accepted
date: 2026-12-05
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-opus-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-05-commits-on-remotes — A commit on any remote is judged by the trusted repository

In the context of telling pushed commits from local work, facing commits that a fork remote holds but the trusted repository does not, the decision is for judging every commit some remote-tracking ref contains by the trusted repository and against treating HTTP 422 as unpushed and against asking the trusted repository about every commit, to achieve that a commit pushed only to a fork cannot pass, accepting that it fails until it reaches the trusted repository.

**Context.** [2026-12-03-hash-in-anchor](2026-12-03-hash-in-anchor.md) judges a pushed commit by GitHub and an unpushed one by git's `G`. [2026-12-05-trusted-repository](2026-12-05-trusted-repository.md) names the one repository GitHub is asked about, which may not hold a commit that another remote holds.

**Decision drivers.** No commit on a remote passes on the pusher's own keyring alone.

**Considered options.**

- A commit no remote-tracking ref contains is judged offline by `%G?` `G`; a commit some remote-tracking ref contains is judged by the trusted repository, and HTTP 422 there fails. Con: a commit pushed only to a fork cannot pass until it reaches the trusted repository.
- HTTP 422 means unpushed, judged by local `%G?` `G`. Con: a commit on a fork passes on any key in the local keyring, contradicting [2026-12-05-trusted-repository](2026-12-05-trusted-repository.md).
- Always ask the trusted repository, even for commits no remote contains. Con: local work needs network and `gh`, and every unpushed commit fails.

**Decision outcome.** Chosen option: every commit some remote-tracking ref contains is judged by the trusted repository, because no commit on a remote then passes on the pusher's own keyring alone. A commit no remote-tracking ref contains is local work, judged offline by git's `%G?` `G`; a commit that the trusted repository does not hold (HTTP 422, "No commit found") fails, naming the trusted repository.

**Consequences.** A commit pushed only to a fork cannot pass `--signatures` until it reaches the trusted repository.
