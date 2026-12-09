---
status: accepted
date: 2026-12-08
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-08-remove-skill-router — Remove the skill-router whole

In the context of the skill-router hook, its trigger table and the text around them, facing a handcrafted table that no skill's triggering relies on, the decision is for removing the hook, the table, the router test, the trigger table of `smith-ctx-claude/REFERENCE.md` and every mention, and against keeping them as an advisory aid, to achieve one trigger text per skill, accepting that a prompt that only names a tool no longer gets a candidate skill from a hook.

**Context.** [2026-11-29-description-only-trigger](2026-11-29-description-only-trigger.md) made the `description` the only trigger and left the hook, the table and their registration in place. Each removed item had a purpose that no longer holds. `smith-ctx-claude/scripts/skill-router.mjs` added a list of candidate skills to a prompt because skills under-triggered (commit `fb9bddd`); the list is advisory, and `smith-ctx-claude/scripts/skill-load-gate.mjs` is what enforces loading. `smith-ctx-claude/skill-triggers.json` held the patterns and seven rule notes for that hook; it has no other reader, and six notes have a counterpart in a skill (the seventh has a near one, in `smith-gh-pr/references/REVIEW-WORKFLOW.md`). `tests/smith-ctx-claude/scripts/skill-router.sh` tested only that hook and table. The trigger table of `smith-ctx-claude/REFERENCE.md` mirrored the table for a reader and had to be kept in step with it. The mentions in `AGENTS.md`, `README.md`, `smith-ctx-claude/references/HOOKS.md` and the plan lines that tell a new skill to register a trigger there described the hook and so go with it.

**Decision drivers.** A trigger lives with the skill it triggers; no second list to keep in step with every new skill; a hook that nothing relies on is a cost without a use; removal by `git rm` is undoable through history.

**Considered options.**

- Keep the hook and table as advisory. Pro: candidate skills on a prompt that names only a tool. Con: a second list that drifts from the descriptions, and a hook that no skill relies on.
- Remove the hook, the table, the test and every mention. Pro: one trigger text per skill. Con: no hook-given candidates.

**Decision outcome.** Chosen option: remove all of it, by `git rm` of the tracked files. The skill-trigger evaluation (`smith-ctx-claude/scripts/skill-trigger-eval.mjs` and its cases, the `skill-trigger.json` files under `evals/`) measures descriptions through the Skill tool listing, is not part of the router, and stays. The documents of this folder stay as the record of both decisions.

**Consequences.** The registration of the hook in each Claude Code profile's `settings.json` is removed by the owner; until then the registered command names a script that no longer exists. A skill that needs more triggering gets it by a clearer `description`, not by a table entry.
