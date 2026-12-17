---
status: accepted
date: 2026-12-16
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-16-config-by-variable — The pi personal-data-guard reads one variable and git, no default file

In the context of the personal-data guard for pi, facing a Claude Code hook that reads a file in a Claude Code configuration folder, the decision is for protecting git's `user.email` and `user.name` plus the strings of the file that `SMITH_PERSONAL_DATA_GUARD_CONFIG` names when it is set, with a notice at the start of a session while it is unset, and against a default file path for pi and against reading the Claude Code folder, to achieve a guard that reads no Claude Code folder and invents no path, accepting that without the variable only git's identity is protected.

**Context.** The hook's default file lives under the Claude Code configuration folder; the variable already overrides it for the hook. No rule names a file for pi, and the variable is not set in the pi launch environment.

**Decision drivers.** Independence of the pi side; no invented path; the user learns when only git's identity is protected.

**Considered options.**

- The variable and git, with a notice. Pro: nothing new to name; the gap is shown.
- A default file under pi's folder. Con: a path that no rule has asked for.
- The Claude Code file. Con: ties pi to a Claude Code folder.

**Decision outcome.** Chosen option: the variable and git. The core takes the file as a parameter, which the Claude Code hook sets to its folder's file and the pi adapter sets to the variable's value or nothing.

**Consequences.** `references/EXTENSIONS.md` says what is protected. A later decision may name a file for pi.
