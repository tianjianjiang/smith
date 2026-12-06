---
status: accepted
date: 2026-11-29
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-11-29-description-only-trigger — Skills trigger by their description

In the context of deciding what makes an agent invoke a skill, facing a handcrafted trigger table that must be kept in step with every skill, the decision is for the frontmatter `description` as the only trigger and against reliance on `smith-ctx-claude/skill-triggers.json`, to achieve one trigger text per skill that cannot drift from the skill, accepting that the router hook gives no guarantee.

**Context.** `smith-ctx-claude/scripts/skill-router.mjs` reads `smith-ctx-claude/skill-triggers.json` and adds candidate skills to a prompt. The table is written by hand, apart from the skills it names.

**Decision drivers.** A trigger lives with the skill it triggers; no second list to keep in sync; the native mechanism works without a hook.

**Considered options.**

- Table as safety net. Pro: deterministic candidates on every prompt. Con: a second list that drifts from the descriptions.
- Description only. Pro: one text per skill. Con: no deterministic fallback.

**Decision outcome.** Chosen option: description only, because the trigger then lives in the skill and cannot drift. The router and its table are advisory and no skill's triggering relies on them; `AGENTS.md` says so.

**Consequences.** A prompt that only names a tool, such as a browser, gets a skill only through that skill's `description`. Hook, table and registration are unchanged by this decision.
