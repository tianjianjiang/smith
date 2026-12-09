---
status: proposed
date: 2026-12-08
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-08-trim-path-once — Trim a path once before judging and prefixing

In the context of `worktree-path-guard.mjs` judging a `relative_path`, facing a path with leading or trailing spaces, the decision is to trim it once and judge and prefix only the trimmed value, and against judging the text as given, to achieve a correction that never holds a stray space or a doubled prefix, accepting that a path with a space at its edge is read as the path without it.

**Context.** The guard judged the untrimmed text and then joined the session's prefix to it, which produced `.claude/worktrees/one/ .claude/worktrees/one/src/alpha.md`; its test asserted that the path is judged as given.

**Decision drivers.** A correction that names a path that exists; one reading of the path for judging and for prefixing; the least change.

**Considered options.**

- Trim once in `pathArgument`. Con: a file name that really begins with a space is read without it.
- Keep judging the text as given and trim only for the prefix. Con: the judged path and the suggested path differ.

**Decision outcome.** Chosen option: trim once in `pathArgument`, because both uses then see the same value and the glob parameters are already trimmed the same way.

**Consequences.** The test case "a path is judged as given, not trimmed" is replaced by cases that expect the trimmed reading. A file whose name begins with a space cannot be named through this guard.
