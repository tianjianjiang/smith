---
status: proposed
date: 2026-12-17
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-opus-4-6"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-17-contract-template-not-extended — The contract template is not extended with an interactive-authentication clause

In the context of a subagent that met interactive authentication it could not complete, facing the choice between adding a clause to the contract template and leaving it to the spawning rule, the decision is to leave the contract template unchanged, and against adding a required clause, to keep the template scoped to read-only discipline and personal data, accepting that the interactive-step instruction is natural language only.

**Context.** The contract template in `smith-subagents/SKILL.md` and its enforcing constant `REQUIRED_CONTRACT` in `smith-ctx-claude/scripts/lib/contract-template.mjs` are scoped to read-only discipline and personal data. The guard `subagent-contract-guard.mjs` checks for exact text.

**Decision drivers.** Changing the template requires updating the constant, the blockquote and the assertion in `tests/smith-ctx-claude/scripts/subagent-contract-guard.sh`. The general criterion in `smith-ctx/SKILL.md` and the spawning rule in `smith-subagents/SKILL.md` address the same gap at the decision point.

**Considered options.**

- Add a clause to the template and guard.
- Leave the template unchanged (chosen).

**Decision outcome.** Chosen option: the second. The scope change to the contract requires a separate owner decision.

**Consequences.** The interactive-step instruction is enforced by natural language only. If a future change extends the contract, this record is superseded.
