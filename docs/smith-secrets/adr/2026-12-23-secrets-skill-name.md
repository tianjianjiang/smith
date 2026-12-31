---
status: accepted
date: 2026-12-23
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-23-secrets-skill-name — The skill is named smith-secrets

In the context of naming the skill of [2026-12-22-secrets-skill](2026-12-22-secrets-skill.md), facing the naming rule `smith-«family»-«member»` of `smith-skills/SKILL.md` and an existing local skill `smith-secret-guard-local`, the decision is the name `smith-secrets`, to achieve a short plural noun that names the thing handled, accepting that it is close to `smith-secret-guard-local` and that the descriptions must keep the two apart.

**Context.** Skill names are nouns, general to specific. A family root exists only when members share knowledge; this skill has no members, so it is a single word like `smith-bm` and `smith-slack`. `smith-secret-guard-local` is gitignored, covers commits to this repository only, and is not part of the published set.

**Decision drivers.** A short name. A noun. No clash with a published skill.

**Considered options.**

- `smith-secrets`.
- `smith-credentials`. Pro: the rules say "credential". Con: the skill also covers personal data, which is not a credential.
- `smith-secret-handling`. Con: a gerund phrase where the rule asks for nouns, and longer.

**Decision outcome.** Chosen option: `smith-secrets`. Its description names credentials and personal data and the situations that trigger it, which separates it from the commit-scan skill.

**Consequences.** If `smith-secret-guard-local` is ever published, one of the two names is revisited. A rename moves the folder, the eval folder, the `README.md` row and the documents together.
