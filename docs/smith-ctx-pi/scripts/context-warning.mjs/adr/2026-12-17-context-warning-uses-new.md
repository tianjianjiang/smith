---
status: proposed
date: 2026-12-17
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-17-context-warning-uses-new — The pi context warning advises /compact and /new

In the context of the context warning for pi, facing Claude Code texts that advise `/clear`, the decision is for texts that advise `/compact` and `/new`, and against `/clear`, to achieve advice that names commands pi has, accepting that the core names no command and each harness words its own advice.

**Context.** Pi has `/compact` and `/new` ("Start a new session", slash-commands.js lines 22 and 23 of pi 1.10.0) and no `/clear`. A general skill names no harness command, so the core maps a percentage to a band and the adapters hold the words.

**Decision drivers.** A command that exists; the Claude Code texts stay as they are.

**Considered options.**

- `/compact` and `/new`. Pro: both exist in pi.
- `/clear`. Con: pi has no such command.

**Decision outcome.** Chosen option: `/compact` and `/new` in `smith-ctx-pi/scripts/context-warning.mjs`; the band comes from `smith-ctx/scripts/lib/context-warning.mjs`.

**Consequences.** The Claude Code hook keeps its own shell thresholds; a pi test asserts that they equal the core's.
