---
status: proposed
date: 2026-12-13
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-13-skill-change-qa — A skill change is quality-assured by protect, fail, change

In the context of changes to a `SKILL.md`, to its `description`, and to the scripts and hooks a skill tells agents to run, facing the pytest rules of `smith-tests` that fit none of them, the decision is that body text is checked by a behaviour eval in the order protect, fail, change, a `description` by the trigger evaluation on both versions, and a script or hook by a shell test at the mirrored path under `tests/`, and against leaving the steps to each author, to achieve a check for every kind of skill change that compares the change with the version before it, accepting that a behaviour-eval run is paid and slow and is run by the author with a key kept for evals.

**Context.** The behaviour-eval runner and the trigger evaluation compare two versions of a skill; the runner's rules are in `docs/smith-skills/scripts/behaviour-eval.mjs/spec.md`, and the home of the cases is recorded in `docs/smith-skills/scripts/behaviour-eval.mjs/adr/2026-12-13-cases-in-evals-tree.md`. No skill says when to use them.

**Decision drivers.** A body-text change alters what an agent does, which only a run of the agent shows; a case written after the change can be fitted to it; the loop's general objective and stopping rule already have one definition, as in `docs/smith-tests/adr/2026-12-09-loop-pointers.md`; tests sit at mirrored paths under `tests/`.

**Considered options.**

- Leave the steps to the author. Pro: no text. Con: the pointer under "Related" stays false and no check is required.
- State the steps in `smith-skills/SKILL.md`, with the loop's general rules by pointer. Pro: the author loads the skill that already governs skill changes; one definition of the general rules. Con: the file grows.
- State the steps in `smith-tests/SKILL.md`. Pro: next to the other testing rules. Con: that skill is about pytest, and a skill change is authoring.

**Decision outcome.** Chosen option: state the steps in `smith-skills/SKILL.md`, and send `smith-tests/SKILL.md` to them with one line. The goal rule and the regression rule are those of `smith-skills/scripts/behaviour-eval-summary.mjs`.

**Consequences.** `smith-skills/SKILL.md` grows by one section. A skill change that touches body text needs a paid run before it is called done. The section depends on the `smith-axiom-objective` anchors, so a change to either changes its pointers.
