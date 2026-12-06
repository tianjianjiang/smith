---
status: proposed
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-printed-text-ignored — Text printed by echo or printf does not change CLAUDE_CONFIG_DIR

In the context of the installed-copy check of the live evals, facing commands that only print the name `CLAUDE_CONFIG_DIR` and made the check fail at random, the decision is for ignoring the arguments of `echo` and `printf`, up to the next `;`, `&`, `|` or newline, when the check looks for a change of the variable, unless that span holds `$(`, a backtick, `<(` or `>(`, and against ignoring every mention of the name in quotes and against ignoring the whole span, to achieve a check that does not depend on what the model prints, accepting that a user function named `echo` and a name printed after a quoted `;` are misjudged.

**Context.** `namesAnInstalledCopy` in `smith-ctx-claude/scripts/lib/eval-profile-rules.mjs` ignores the default of `${CLAUDE_CONFIG_DIR:-…}` while the command leaves the variable alone, and read any mention of the name as a change. `echo "CLAUDE_CONFIG_DIR=…"` therefore turned a harmless read into a failure.

**Decision drivers.** A change of the variable must never be missed; change as little as can work; no shell parser.

**Considered options.**

- Ignore every mention of the name inside quotes. Pro: short. Con: `sh -c 'CLAUDE_CONFIG_DIR= …'` is a real change and is quoted.
- Ignore the whole `echo` or `printf` span. Pro: simplest. Con: misses `echo "$(unset CLAUDE_CONFIG_DIR; cat …)"`, a real change inside a substitution.
- Ignore the span unless it runs a command. Pro: only literal printed text is ignored. Con: a regular expression, not a parser.

**Decision outcome.** Chosen option: ignore the span unless it holds a command substitution, backticks or a process substitution. A change that sits in such a span is still read as a change.

**Consequences.** Misjudged on purpose: a function or alias named `echo` that runs its arguments (a change missed), and a name printed after a `;` inside a quoted string (a change assumed). The second open question of `intent.md` asks whether more is wanted.
