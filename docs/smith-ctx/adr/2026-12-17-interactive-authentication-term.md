---
status: accepted
date: 2026-12-17
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-opus-4-6"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-17-interactive-authentication-term — "Interactive authentication" as the class term for browser-specific cases

In the context of naming the class of steps a delegate cannot complete on behalf of the user, facing the choice of term, the decision is to use "interactive authentication" for browser-specific cases and "an interactive step the delegate cannot complete" for the general case, and against "human check", "human interaction proof" and "user presence", to reuse the term `smith-mcp-browser/SKILL.md:246` already defines and to ground it in an established ontology, accepting that no single OLS4 entry covers the exact class.

**Context.** `smith-mcp-browser/SKILL.md:246` already uses "interactive authentication" for the list: login wall, SSO redirect, MFA prompt, captcha. IAO:0020023 "authentication" (Information Artifact Ontology, `http://purl.obolibrary.org/obo/IAO_0020023`): "Authentication is the act of checking or verifying an identity claim (that is either tacit or explicit)." The adjective "interactive" qualifies it to those requiring real-time human presence.

**Decision drivers.** No invented terms; reuse a term the skill already defines; ground in an ontology where one exists.

**Considered options.**

- "Interactive authentication" for browser cases, descriptive phrase for the general case (chosen).
- "Human check" (not in any ontology).
- "Human interaction proof" (captchas only, narrower).
- "User presence" / "user verification" (W3C WebAuthn, FIDO2 physical device only).

**Decision outcome.** Chosen option: the first.

**Consequences.** The general rules in `smith-ctx` and `smith-subagents` use "an interactive step the delegate cannot complete". The harness members use "interactive authentication" where the context is browser-specific.
