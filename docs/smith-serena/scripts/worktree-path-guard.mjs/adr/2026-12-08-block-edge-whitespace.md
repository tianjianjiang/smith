---
status: proposed
date: 2026-12-08
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-08-block-edge-whitespace — Block a path with edge whitespace instead of correcting it

In the context of `worktree-path-guard.mjs` judging a `relative_path`, facing a path with leading or trailing whitespace, the decision is to judge the text as Serena joins it and, when the guard would act, block with a message that names the exact string and asks for the call again without the edge whitespace, and against trimming the path before judging and prefixing, to achieve a block that never suggests a doubled or spaced path and never judges a file Serena does not write, accepting one extra round trip for such a call.

**Context.** The guard judged the text as given and then joined the session's prefix to it, which produced `.claude/worktrees/one/ .claude/worktrees/one/src/alpha.md`. Serena does not trim `relative_path`; it joins the raw string to the project root, so ` /../src/new.md` lands at `/repo/src/new.md` while its trimmed form is outside the root.

**Decision drivers.** The guard must judge the file Serena writes; no suggestion built from a spaced path; the least change.

**Considered options.**

- Block with the exact string quoted. Con: one extra round trip.
- Trim once, then judge and prefix. Con: the guard judges a path Serena never writes, so a write into the primary checkout can pass.
- Judge as given and trim only the suggestion. Con: the suggested path differs from the judged one.

**Decision outcome.** Chosen option: block, because the guard then judges exactly what Serena resolves and builds no suggestion from a path that has edge whitespace.

**Consequences.** `smith-serena/references/HOOKS.md` gains a row for the block. The glob parameters stay trimmed and prefixed as before. A file whose name has edge whitespace cannot be named through this guard.
