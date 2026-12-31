---
status: accepted
date: 2026-12-22
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-22-readme-hook-table — No hook table; each owner lists its hooks and a test checks both ways

In the context of a README hook table of about thirty rows that `tests/smith-ctx-claude/hooks.json.sh` reads and that repeats what the owning skills keep in their `HOOKS.md` references, facing a front page that must not hold hook registration or hook descriptions, the decision is for no hook table anywhere, `smith-ctx-claude/hooks.json` as the registry, the first folder of a script's path as its owner, and one row per hook in the overview table of the owner's `references/HOOKS.md`, checked in both directions by `tests/smith-ctx-claude/hooks.json.sh`, and against moving the table to the `smith-ctx-claude` reference, to achieve one place per fact and a test that fails when a registry entry and an overview row disagree, accepting that eight hooks of `smith-ctx-claude/scripts/` get an overview row in the `smith-ctx-claude` reference in addition to the rows that `smith-mode-plan-claude/references/HOOKS.md` holds.

**Context.** `smith-git`, `smith-standards` and `smith-serena` already have overview tables, and so has `smith-ctx-claude`; every row of the old README table has a row in one of them. `smith-ctx-claude` owns `hooks.json`.

**Decision drivers.** The README names no hook; each hook is described once, by its owner; the registry and the descriptions cannot drift without a failing test.

**Considered options.**

- No hook table, rows in the owners' references, a two-way test. Pro: no repetition; the test covers what the README table covered, and more. Con: the eight hooks without a row need one.
- Move the whole table to the `smith-ctx-claude` reference. Pro: the outline as drafted. Con: it repeats the rows of three other skills.
- Move only the hook, script and owner columns. Pro: no description repeated. Con: a second list of every hook.

**Decision outcome.** Chosen option: no table, rows with the owners, the two-way test.

**Consequences.** `tests/smith-ctx-claude/hooks.json.sh` fails on a registered script without a row in its owner's overview and on an overview row whose script is not registered under that owner. The README points to the four references, to `hooks.json` and to `smith-ctx-pi/references/EXTENSIONS.md`.
