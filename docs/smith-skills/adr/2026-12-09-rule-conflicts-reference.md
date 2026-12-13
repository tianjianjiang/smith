---
status: accepted
date: 2026-12-09
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-09-rule-conflicts-reference — The rule-conflict method is an authoring reference

In the context of two written rules that disagree on one case, facing a method for reconciling them that exists only as an unmerged run-time procedure of `smith-guidance`, the decision is to keep the method as the reference `smith-skills/references/RULE-CONFLICTS.md` for authors of skills, rule files and instruction files, and against a run-time procedure in `smith-guidance`, to achieve a method that is read by the one who can change the rules without adding to an always-loaded skill, accepting that an agent that meets two rules while working has no procedure beyond the ones already loaded.

**Context.** An agent that meets two rules at run time is already served by "Ask instead of assuming" in `smith-guidance/SKILL.md` and by the decided rule texts. The one who can reconcile two rules is the author who writes or changes one of them.

**Decision drivers.** `smith-guidance` is always loaded, so each line costs every session; the method's steps (list, confirm, trace to the source and its Why, generate candidates, apply precedence or frozen text, write the outcome once) serve the author; a check for a rule held in two places waits for the skill atomization.

**Considered options.**

- A run-time procedure in `smith-guidance`. Pro: the agent has the method at hand. Con: it repeats rules that are loaded already and grows an always-loaded skill.
- An authoring reference in `smith-skills`, reached by one line. Pro: read when a rule is written or changed; no change to an always-loaded skill. Con: an agent at run time does not meet it.
- No written method. Pro: no text. Con: the method stays on an unmerged branch.

**Decision outcome.** Chosen option: the authoring reference in `smith-skills`, reached by one line under "Related" of `smith-skills/SKILL.md`. The steps that serve only an agent at run time are dropped. The conflict check is not built.

**Consequences.** `smith-skills/SKILL.md` grows by one line. The reference points to `smith-guidance` and `smith-axiom-identifier` as whole skills, so a change to either can change what the reference relies on. The branch `docs/rule-conflicts-procedure` is not merged.
