---
status: accepted
date: 2026-12-22
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-22-secrets-skill — A small harness-neutral skill holds the credential rules

In the context of no skill saying how an agent handles a credential or personal data, facing rules that apply in every harness and to every task that reads, scans or records, the decision is one new small skill, not always loaded and naming no harness, that holds the rules never to print or store a credential, to detect one by counting matches only, and to keep literal detection markers out of notes and memories, with a reference file that holds as an example, not as a rule, how to scan a compressed store such as LevelDB pages with Snappy blocks, to achieve one home for these rules that loads only when a task needs it, accepting that the skill must be found by its description.

**Context.** `smith-guidance`, `smith-standards` and `smith-removal` hold no rule on credentials. `personal-data-guard` blocks one kind of tool input and prints no match, but is a guard, not guidance for the other routes a value takes. `smith-secret-guard-local` is gitignored and covers commits to this repository only.

**Decision drivers.** Atomic skills (`smith-skills/SKILL.md`). A rule needed by every harness lives in no harness-specific skill. An always-loaded skill costs context on every task, and these rules matter only when a task touches a credential.

**Considered options.**

- Add the rules to `smith-guidance` Safety Rules. Con: the rules load on every task, and the compressed-store example does not belong in a file of that size.
- Extend `smith-secret-guard-local`. Con: it is gitignored and covers commits to this repository only.
- A new skill that is not always loaded.

**Decision outcome.** Chosen option: a new skill that is not always loaded. It holds the three rules in `SKILL.md` and the compressed-store example in `references/COMPRESSED-STORES.md`. It has a trigger eval and a row in the skills table of `README.md`, and no entry in `AGENTS.md`.

**Consequences.** The rules reach an agent only when the description matches the task, so the trigger eval carries the weight that always-loading would. The durable evidence path stays in `smith-checkpoint`, and `smith-secret-guard-local` is unchanged.
