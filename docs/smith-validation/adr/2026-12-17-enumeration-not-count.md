---
status: accepted
date: 2026-12-17
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-17-enumeration-not-count — Present the enumeration, never a tallied count

In the context of the bullet "Re-derive presented aggregates" in `smith-validation/SKILL.md`, facing counts that a model tallies and gets wrong even after it re-ran the enumeration, the decision is to replace the bullet with one that has the agent present the items themselves, listed by a script from the primary source, or cited with that script's output, in the session that presents them, and against keeping the re-derived count as the presented value, to achieve a report whose every claim a reader can check against listed items, accepting that a report of many items is longer than a number.

**Context.** The bullet treats a count as a derived value and asks for a re-run of the enumeration, but it still lets the agent state the count, and the agent tallies it. The text before the change is [smith-validation/SKILL.md lines 139-142](https://github.com/tianjianjiang/smith/blob/c960ebb7/smith-validation/SKILL.md#L139-L142).

**Decision drivers.** A model's tally is unreliable; a listed item can be checked; a number from a script has a source; the always-loaded skills stay as they are.

**Considered options.**

- Keep the bullet and add a second check of the count. Pro: reports stay short. Con: the count is still a model's tally.
- Forbid every number. Pro: one plain rule. Con: a measured value such as a script's total, which `smith-guidance/SKILL.md` asks for in a full scan, would be forbidden.
- Present the items and allow a number only as a measured or documented value with its source. Pro: every claim is checkable and a script's total stays. Con: longer reports.

**Decision outcome.** Chosen option: the third. The bullet "Show the enumeration, not a count" replaces "Re-derive presented aggregates"; a mismatch between any earlier count and the enumeration is a finding. `smith-guidance/SKILL.md` is not changed.

**Consequences.** `smith-validation/SKILL.md` changes by one bullet; reports list items where they gave a number. The behaviour of the rule is checked by two cases under `evals/smith-validation/SKILL.md/`.
