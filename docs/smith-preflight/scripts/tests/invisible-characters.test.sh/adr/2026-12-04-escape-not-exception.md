---
status: proposed
date: 2026-12-04
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-04-escape-not-exception — A legitimate invisible character is built from an escape, not excepted

In the context of the invisible-character test and a deliberate U+200B in `smith-style/scripts/tests/attribution.test.sh`, facing a choice between excepting that character and rewriting the file, the decision is for building the character at run time from a visible escape, and against an exception for a specific character, to achieve a repository whose files hold no invisible character, accepting that a use which cannot be rewritten needs an allowlist entry later.

**Context.** [2026-12-04-one-git-grep-test](2026-12-04-one-git-grep-test.md) rejects the classes in every tracked text file. The one known use is a test that a zero-width character cannot hide an `Assisted-by` line.

**Decision drivers.** No exception by character; a legitimate use is known by location and reason; least change that can be undone.

**Considered options.**

- Rewrite the line to build the character with `printf`. Con: the line no longer shows the character.
- Allowlist the literal. Con: an exception tied to one character, and the literal stays unreadable.

**Decision outcome.** Chosen option: rewrite, because the file then holds no invisible character and the test needs no allowlist. Where a rewrite is impossible, an allowlist entry names path, line, code point and reason; the same character elsewhere still fails. None exists today, so the test holds no allowlist.

**Consequences.** Line 192 of `smith-style/scripts/tests/attribution.test.sh` builds U+200B from `printf '\342\200\213'`; the rewrite ships in the pull request of the test.
