---
status: accepted
date: 2026-12-23
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-23-secrets-rule-scope — The first two rules cover personal data as well as credentials

In the context of the skill of [2026-12-22-secrets-skill](2026-12-22-secrets-skill.md), facing a guard that already blocks one kind of personal data in tool input and no rule on what an agent stores or prints, the decision is that the rules "never print or store" and "detect by counting" name a credential and the user's personal data together, and the rule on markers and the compressed-store example name credentials only, to achieve one behaviour for two things an agent must not leak, accepting that the guard remains the only check of identity strings.

**Context.** `personal-data-guard` (`smith-ctx-claude/references/HOOKS.md`) blocks a tool call that spells out a listed string and says the refusal never prints the matched string. It does not stop a value from reaching a note. A detection marker is a pattern for a credential, so the third rule has no personal-data case.

**Decision drivers.** One rule for the same act. No restatement of the guard. No rule the repository does not need.

**Considered options.**

- Credentials only in every rule. Con: an agent that scans for an address would print it, and the guard never sees a command that only reads.
- Credentials and personal data in every rule. Con: the marker rule has no personal-data case, so the words would be empty.
- Credentials and personal data in the first two rules, credentials only in the rest.

**Decision outcome.** Chosen option: the third. The skill does not describe the guard, its configuration or its refusal.

**Consequences.** If the owner rules credentials only, one word leaves two bullets and the description. A later pointer from the guard's refusal to this skill (see the open question of `intent.md`) is consistent with this scope.
