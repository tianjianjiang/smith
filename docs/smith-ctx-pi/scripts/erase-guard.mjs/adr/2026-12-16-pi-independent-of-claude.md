---
status: accepted
date: 2026-12-16
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-16-pi-independent-of-claude — Pi guards use neutral cores and read nothing of Claude Code

In the context of bringing the objectives of smith's Claude Code hooks to pi, facing guards whose logic sits inside Claude Code hook scripts, the decision is for a harness-neutral core in the skill that holds the rule plus one pi adapter per guard that reads no Claude Code folder, file or variable and runs no Claude Code hook, and against importing from `smith-ctx-claude`, against running the hook scripts from pi, and against a third-party package, to achieve guards that work in pi without Claude Code installed, accepting that logic now inside a hook script has to move before pi can use it.

**Context.** The external-write guard of pi already follows this pattern ([2026-12-09-pi-confirm-dialog](../../external-write-guard.mjs/adr/2026-12-09-pi-confirm-dialog.md)). Other guards import helpers from `smith-ctx-claude/scripts/lib/`, read a Claude Code transcript or a Claude Code configuration folder, or answer in the hook JSON format. A pi extension that did the same would fail where Claude Code is absent and would tie two harnesses together.

**Decision drivers.** Independence of the pi side; one place for each rule's logic; the Claude Code verdicts stay as they are.

**Considered options.**

- Neutral core in the skill of the rule plus a thin adapter per harness. Pro: each harness only translates its own input and output.
- Pi extensions that import `smith-ctx-claude` helpers. Con: couples pi to Claude Code files.
- Pi extensions that run the hook scripts as child processes. Con: needs the hook JSON format and the Claude Code folders.
- A third-party package of pi guards. Con: outside the repository's own rules and tests.

**Decision outcome.** Chosen option: the neutral core plus a thin adapter per harness. A core leaves `smith-ctx-claude/` when a pi adapter needs it (here `smith-git/scripts/lib/shell-scan.mjs` and `smith-removal/scripts/lib/erasing-commands.mjs`), and the Claude Code hook becomes an adapter over the same core with unchanged behaviour.

**Consequences.** Each guard costs one move of its logic, proved by the existing Claude Code test and a before and after comparison. A test reads each pi adapter and core and fails when it names `smith-ctx-claude`, `.claude` or a Claude Code variable.
