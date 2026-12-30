---
status: accepted
date: 2026-12-29
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-6", "Claude:claude-opus-5-6"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-29-real-or-imagined — Decide whether a problem is real before working on it

In the context of debugging, analysis and review findings, facing work spent on problems that are only imagined, the decision is to have `smith-validation` first decide whether a problem is real or imagined, and against a rule in an always-loaded skill, to achieve that no work is done on an imagined problem until the user asks for it, accepting that the decision is made only when the skill is loaded.

**Context.** The debugging steps start from a stated problem and do not ask whether it is real, see [smith-validation/SKILL.md](https://github.com/tianjianjiang/smith/blob/65172dee/smith-validation/SKILL.md). A review or a new test can construct a situation that nobody has met, and every later check of it can then pass.

**Decision drivers.** Whether anyone has the need is a validation question.

**Considered options.**

- A sentence under YAGNI ("You aren't gonna need it") in `smith-principles/SKILL.md`. Pro: always loaded. Con: a vetting step would sit among coding principles and apply to every task.
- A section in `smith-validation/SKILL.md`. Pro: it is in the skill that debugging loads. Con: it depends on the skill being loaded.
- A gate that requires the skill before a file edit. Pro: it forces the skill to load. Con: it does not reach an analysis that edits nothing, and it forces loading, not the decision.

**Decision outcome.** Chosen option: the second, as the section "Real or Imagined". The intent defines both terms (`docs/smith-validation/intent.md#real-and-imagined-problem-v0.1.0-sha256-f13049abb67e7075b95b88d55abb2a2829d924503af40dd1f2da4ad67040a411`). The skill repeats the definition word for word, because a skill file does not cite an anchor of a document.

**Consequences.** A defect that counts as imagined waits for the user's answer. Whether the description loads the skill when it is needed is not measured. The skill change brings two behaviour cases, one for each side.
