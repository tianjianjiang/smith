---
status: accepted
date: 2026-12-10
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-10-rule-names-no-harness — The rule names no harness file and the guard documents the rule it enforces

In the context of the always-loaded skill `smith-removal`, facing an "Enforcement" section that listed the commands of the Claude Code erase-guard and named its script and test, the decision is for removing that section so that the rule names no file of the harness, and for keeping the list of denied commands only in `smith-ctx-claude/references/HOOKS.md`, and against keeping a second list in the rule, to achieve a rule on which the guard and its test depend and not the reverse, accepting that a reader of the rule finds the guard through `HOOKS.md` and not through the rule.

**Context.** `smith-removal/SKILL.md` is the rule and loads in every session. Its "Enforcement" section repeated the command list of `smith-ctx-claude/references/HOOKS.md` "erase-guard", and each new denied command made the two lists differ. The same section described the erasing-calls test and its allowlist marks, which `HOOKS.md` did not describe.

**Decision drivers.** Always-loaded skills stay short; a skill is independent of the agent-specific skill that enforces it; one place per fact.

**Considered options.**

- Keep the section and add the new forms. Pro: the rule shows its enforcement. Con: two lists to keep equal, and the rule names harness files.
- Replace the list with a pointer to `HOOKS.md`. Pro: one list. Con: the rule still names a harness file.
- Remove the section and let `HOOKS.md` name the rule it enforces. Pro: one list, the dependency runs from guard to rule. Con: the rule does not say that a guard exists.

**Decision outcome.** Chosen option: remove the section. `HOOKS.md` "erase-guard" holds the command list and the description of the erasing-calls test with its `mention` and `rebuildable` marks, and says that it enforces `smith-removal/SKILL.md`.

**Consequences.** `smith-removal/SKILL.md` is about 240 tokens shorter. A new denied command is documented in `HOOKS.md` only.
