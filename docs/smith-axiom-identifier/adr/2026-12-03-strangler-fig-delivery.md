---
status: accepted
date: 2026-12-03
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-opus-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-03-strangler-fig-delivery — Strangler fig delivery with a transitional precedence rule

In the context of moving the locator rules of `smith-standards` and `smith-guidance` into `smith-axiom-identifier`, facing `smith-guidance` over its token budget and tests and evaluations not yet ready, the decision is for three pull requests in the strangler fig pattern with a transitional precedence rule and against one pull request that changes all three skills, to achieve a skill that ships first and takes over rule by rule, accepting that old and new rules run in parallel for a while.

**Context.** `smith-guidance` is over its token budget, and tests and evaluations are not yet ready. The strangler fig pattern grows a new system around an old one until the old one can be removed, https://martinfowler.com/bliki/StranglerFigApplication.html .

**Decision drivers.** Ship the always-loaded fix early; never leave two rules on one topic without saying which holds.

**Considered options.**

- Three pull requests: expand, migrate, contract. Pro: each lands small and green. Con: two locator rules coexist until the last one.
- One pull request changing all three skills. Pro: no parallel rules. Con: waits on `smith-guidance`'s split and budget.

**Decision outcome.** Chosen option: three pull requests, expand, migrate and contract, because the always-loaded fix ships early and each pull request lands small and green. Expand: `smith-axiom-identifier` ships with its check, tests, intent and records, the `smith-skills` rule, and the "Always loaded" line of `AGENTS.md` as the switch, without changing `smith-guidance` or `smith-standards`. Migrate: the locator rule of `smith-standards` becomes a pointer. Contract: the locator rule of `smith-guidance` becomes a pointer with that skill's own split. Until each is migrated, a lower skill's rule on references that differs from `smith-axiom-identifier`'s yields to it; the known ones are the locator rules of `smith-guidance` and `smith-standards`, and `smith-axiom-identifier` states this; the statement sits outside its anchored sections, so removing it changes no anchor.

**Consequences.** The precedence statement is removed when the contract pull request lands.
