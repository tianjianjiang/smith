---
status: accepted
date: 2026-12-08
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-08-retire-ralph — smith-ralph is retired and Ralph is removed from the live text

In the context of the Ralph loop, facing a skill, its pointers, its exceptions in other rules, and hook code and tests that serve a loop which is deprecated, the decision is for retiring `smith-ralph` to `.deprecated/` and removing every other mention of Ralph outside `docs/` and the recorded evaluation results, and against keeping the skill live, against restoring a fallback for it and against rewording its mentions while keeping the name, to achieve one live text with no loop that nobody maintains, accepting that a loop's local commits are no longer excepted from the rule that a commit message is shown for a yes.

**Context.** [2026-11-29-retired-skills-folder](2026-11-29-retired-skills-folder.md) decides where a retired skill goes, and [2026-11-29-retire-mode-auto](2026-11-29-retire-mode-auto.md) applies it to one skill. Ralph is deprecated. The hook functions that served it were removed earlier, so nine cases of `tests/smith-ctx-claude/scripts/inject-plan.sh` ran against nothing and sat behind a guard.

**Decision drivers.** One source for each rule; no rule that makes an exception for a deprecated mechanism; every operation must be undoable; a rewritten sentence holds no word of what it no longer serves.

**Considered options.**

- Keep the skill live. Pro: no move. Con: a deprecated pattern stays loadable and pointed to.
- Restore a fallback for the loop. Pro: the skipped cases run again. Con: it keeps the deprecated pattern.
- Retire the skill to `.deprecated/` and remove the mentions. Pro: undoable, one live text. Con: five rules lose an exception.
- Erase the skill. Pro: no leftover. Con: not undoable outside history.

**Decision outcome.** Chosen option: retire the skill and remove the mentions. The skill and its eval file move whole, its pointers and catalog lines go, sections that served only Ralph go, sentences whose rule holds without it are rewritten without it, and the Ralph helpers, comments and cases of the context hooks and their test go.

**Consequences.** A commit message under a loop is shown for a yes like any other. The result files under `smith-ctx-claude/references/` keep their text. The guard of Tests 23 to 31 and the decision that kept it end with the cases.
