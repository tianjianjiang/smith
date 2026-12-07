---
status: accepted
date: 2026-11-29
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-11-29-retire-mode-auto — smith-ctx-claude-mode-auto is retired

In the context of the auto-mode skill, facing rules that always-loaded skills already state and product facts that the official documentation owns, the decision is for retiring `smith-ctx-claude-mode-auto` to `.deprecated/` and keeping three parts elsewhere, and against keeping it live or erasing it, to achieve one source for each rule and fact, accepting that a reader of the retired skill follows its replacement.

**Context.** [2026-11-29-retired-skills-folder](2026-11-29-retired-skills-folder.md) decides where a retired skill goes. The skill's denial-handling rules are general, and its product facts go stale in a copy.

**Decision drivers.** One source for each rule; the official documentation owns product facts; every operation must be undoable.

**Considered options.**

- Keep the skill live. Pro: no move. Con: duplicate rules and stale facts.
- Retire it to `.deprecated/`. Pro: undoable, not loaded. Con: its parts need new homes.
- Erase it. Pro: no leftover. Con: not undoable outside history.

**Decision outcome.** Chosen option: retire it. The pre-approval rules stay in `smith-removal`, the model-safeguard fallback goes to `smith-ctx-claude`, the `git branch -D` worktree fact goes to `smith-worktree`, and `smith-ctx-claude` holds one line with the URL of the official auto-mode documentation.

**Consequences.** The router entries of the skill go; the result files under `smith-ctx-claude/references/` keep their text.
