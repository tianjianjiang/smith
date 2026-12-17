---
status: proposed
date: 2026-12-16
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-16-no-opt-out-in-pi — The pi branch-guard has no per-repository opt-out file

In the context of the branch-guard for pi, facing a Claude Code hook that is switched off per repository by a marker file under a Claude Code folder, the decision is for no opt-out in pi, and against reading that marker and against a new marker path, to achieve a pi guard that reads nothing of Claude Code and invents no path, accepting that a repository cannot switch the guard off for pi.

**Context.** The hook turns off when `.claude/branch-guard.disabled` exists in the repository root. A pi extension that read it would read a Claude Code folder, and no rule has named a marker for pi.

**Decision drivers.** Independence of the pi side from Claude Code; no invented path.

**Considered options.**

- No opt-out in pi. Pro: nothing new to name or read.
- Read the Claude Code marker. Con: ties pi to a Claude Code folder.
- A new marker file. Con: a path that no rule has asked for.

**Decision outcome.** Chosen option: no opt-out. The core takes the marker as a parameter, which the Claude Code hook sets and the pi adapter leaves empty.

**Consequences.** To edit on the default branch in pi, the extension is left out of the settings or pi starts with `-ne`. A later decision may add a marker for pi.
