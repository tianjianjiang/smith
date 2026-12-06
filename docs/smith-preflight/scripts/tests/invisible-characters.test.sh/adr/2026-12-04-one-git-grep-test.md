---
status: proposed
date: 2026-12-04
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-04-one-git-grep-test — One git grep test rejects invisible characters

In the context of tracked text files that may hide invisible or control characters, facing no established linter that covers every class, the decision is for one test that runs `git grep -P` over all tracked text files, and against adopting anti-trojan-source or markdownlint-cli2, to achieve full class coverage with no new dependency, accepting that the character classes are kept in the test.

**Context.** A research of 2026-12-03 found no linter alone that covers bidirectional controls, zero-width characters, Unicode tag characters, variation selectors, non-ASCII spaces and control characters. The repository has no npm dependency.

**Decision drivers.** Full coverage of the classes; no dependency; one reviewable pull request.

**Considered options.**

- One `git grep -P` test. Con: the class list is ours to maintain.
- anti-trojan-source and markdownlint-cli2. Con: the first npm dependency, and neither covers every class alone.

**Decision outcome.** Chosen option: the `git grep -P` test, in its own pull request, because it covers every class with tools already present.

**Consequences.** `smith-preflight/scripts/tests/invisible-characters.test.sh` holds the class list and runs wherever the repository's tests run. Tab, line feed and carriage return are allowed; the pattern starts with `(*UTF)` so the result does not depend on the locale.
