---
status: accepted
date: 2026-12-05
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-opus-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-05-signer-role — Signers need the maintain or admin role

In the context of deciding whose signatures make anchored content authentic, facing a repository owner test that fails for organization-owned repositories, the decision is for GitHub's role-based access control with the maintain or admin role and against the owner test, write or higher, and admin only, to achieve one rule that holds for personal and organization repositories, accepting one more GitHub lookup per signer.

**Context.** [2026-12-03-hash-in-anchor](2026-12-03-hash-in-anchor.md) makes authenticity rest on signatures GitHub verifies. Which accounts may sign was first tied to the repository's owner, which fails when an organization owns the repository.

**Decision drivers.** Works for organization-owned repositories; follows GitHub's own grants; a failed lookup never passes.

**Considered options.**

- The repository's owner. Pro: one account to check. Con: fails for organization-owned repositories.
- Write or higher. Pro: every committer passes. Con: anyone who may push may change anchored content.
- Maintain or admin. Pro: limited to accounts that manage the repository. Con: a maintainer must make or merge every change to anchored content.
- Admin only. Pro: the narrowest set. Con: maintainers cannot change anchored content.

**Decision outcome.** Chosen option: maintain or admin, because it works for organization-owned repositories, follows GitHub's own grants and is limited to accounts that manage the repository. A pushed commit counts when GitHub verifies its signature and its committer holds the maintain or admin role on the repository: `role_name` from `GET /repos/{owner}/{repo}/collaborators/{username}/permission`, the highest role across repository, team, organization and enterprise grants. For a commit GitHub's web-flow key signed, the `merged_by` account of the merged pull request that holds the commit must hold that role; a web-flow commit with no such pull request or no `merged_by` fails.

**Consequences.** `--signatures` reads each signer's role from GitHub; a role lookup that cannot be made stops it with exit 2.
