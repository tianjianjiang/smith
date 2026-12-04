---
status: accepted
date: 2026-12-03
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-opus-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-03-hash-in-anchor — The hash lives in the anchor; no lock file

In the context of content hashes for anchored sections, facing a choice between the anchor and a lock file as their home, the decision is for the hash inside the anchor and every pointer and against a lock file, to achieve pointers that each verify alone, accepting long pointers.

**Context.** A content hash can sit in the anchor or in a lock file that maps short anchors to hashes, as an earlier branch of this repository tried.

**Decision drivers.** Each pointer verifiable on its own; one place to read.

**Considered options.**

- Hash in the anchor and in every pointer. Pro: a pointer verifies alone. Con: long pointers.
- A lock file with short anchors. Pro: short pointers. Con: a second file to keep in step, and a pointer alone proves nothing.

**Decision outcome.** Chosen option: hash in the anchor and in every pointer, because each pointer is then verifiable on its own. The hash lives in the anchor and in every pointer, as [2026-12-03-anchor-form](2026-12-03-anchor-form.md) defines it; there is no lock file. A check recomputes each anchored section's hash and compares it with the anchor and every pointer. The hash detects a change to the section; authenticity comes from signatures GitHub verifies, with no key list in the repository. The default check is offline: hashes, anchors and pointers. `--signatures`, run before a push, takes the commit that last changed each anchored `smith-axiom-*` skill: a pushed commit counts when GitHub's API reports `commit.verification.verified` true; an unpushed one only when git reports `G` (`U` and `E` do not count). When GitHub, `gh` or `gpg` cannot be reached, it exits 2 and never passes. Pull requests merge by squash after a signed rebase, not by rebase-and-merge, which GitHub says adds commits without signature verification (https://docs.github.com/en/authentication/managing-commit-signature-verification/about-commit-signature-verification).

**Consequences.** The default check reads only the repository's tracked files and runs in every test. `--signatures` also reads commit history and asks GitHub about pushed commits; in a shallow clone, or without `gh`, `gpg` or a network, it stops with exit 2.
