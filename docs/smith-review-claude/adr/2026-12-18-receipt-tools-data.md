---
status: proposed
date: 2026-12-18
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-18-receipt-tools-data — The receipt checker reads its tools from the member's data file

In the context of the review receipt script of `smith-review`, which named the Claude Code tools and toolkit agents in code, the decision is for moving them to `smith-review-claude/review-tools.json`, read by the generic script as a profile that applies when its tool is named or when its `activeWhenEnv` variable is set, and against keeping the list in the generic code or in an adapter module, to achieve that the generic code names no harness and no receipt that `origin/main` refuses in Claude Code starts to pass there, accepting that a receipt written in a shell Claude Code did not spawn is held to a profile only by the tools it names.

**Context.** The tool list was Claude Code-specific (`smith-review/scripts/lib/review-receipt.mjs`). `/smith-preflight` calls `review-receipt.mjs check` without arguments, so the script has to choose the rule from the line and the environment. Claude Code documents `CLAUDECODE`, set to `1` in the subprocesses it spawns (https://code.claude.com/docs/en/env-vars, retrieved 2026-12-18).

**Decision drivers.** The neutral core carries no harness word; each adapter owns its words; receipts of merged history stay valid; no new way to pass.

**Considered options.**

- Data file per member, with an optional `activeWhenEnv` field. Pro: no code in the member; the generic code reads only field names. Con: a shell that Claude Code did not spawn lacks the variable.
- An adapter module per member. Pro: any rule is possible. Con: code in a skill folder for what is a list.
- A `--profile` flag. Pro: explicit. Con: `/smith-preflight` calls `check` without arguments.

**Decision outcome.** Chosen option: the data file with `activeWhenEnv`, because it is the smallest form that keeps the core neutral and closes the way around the profile in Claude Code.

**Consequences.** A line that names a tool of a profile satisfies that whole profile. A line that names no profile tool needs one well-formed entry, unless a profile is active by its variable. A harness without a member names its own tools and is held to the entry syntax only.
