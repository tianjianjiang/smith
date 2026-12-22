---
status: accepted
date: 2026-12-23
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-23-future-event-wording — One last bullet, general wording, MINOR version

Pointers in this file need the smith-axiom skills; if one is not loaded, stop and ask the user.

In the context of the bullet that [2026-12-22-future-event-rule-home](2026-12-22-future-event-rule-home.md) places in "Stopping Rule", facing a choice of wording, position and version, the decision is the bullet "A fix that waits on a later event stays open: record the check and what triggers it" as the last bullet of the section, with the anchor moving from v0.2.0 to v0.3.0, and against a longer wording that names an open item and a signal, against a wording that names a store or a time, against a rule limited to a loop and against a PATCH version, to achieve a rule that holds in any harness and tells the reader what to leave behind in few words, accepting that the section grows by one bullet.

**Context.** The case that raised the rule is a store that compacts at an unknown time; the rule must not name it. [2026-12-13-done-and-flag-rule](2026-12-13-done-and-flag-rule.md) took a MINOR version for an added bullet, and OB-5 of `docs/smith-axiom-objective/spec.md` limits the member to general wording. The checkpoint line that points to the rule reads "Next steps: action verb + brief context; for a fix that waits on an event, see `@smith-axiom-objective/SKILL.md#stopping-rule-v0.3.0-sha256-27f71975fd665a3e76227160550cc5e26fa693ce8832a93f1c78e220d9071fe7`".

**Decision drivers.** General wording; brevity; the rule names what to record (the check and its trigger) and says that the fix stays open until then; the version rule of `smith-axiom-identifier/SKILL.md` "Anchor".

**Considered options.**

- "A fix that waits on a later event stays open: record the check and what triggers it". Pro: short; "stays open" ties it to the objective specification; no store is named. Con: "later event" is broad.
- "A fix that takes effect only after a future event is not done: record an open item that names the check and the signal that triggers it". Pro: explicit. Con: longer, with two terms ("open item", "signal") that the one verb "stays open" makes unnecessary.
- The same with a time, "when the time is unknown". Pro: matches the case. Con: the rule also holds when the time is known, and the check still needs to be recorded.
- A bullet saying the loop is not converged. Pro: fits the section. Con: a fix is not always a loop.
- A PATCH version. Pro: smaller change. Con: the meaning grew, so the convention asks for MINOR.

**Decision outcome.** Chosen option: the first, as the last bullet of the section, with v0.3.0.

**Consequences.** The pointers of `smith-checkpoint`, `smith-review`, `smith-skills`, `smith-tests` and `smith-validation`, and the searches in `docs/smith-tests/`, carry the new id. `smith-axiom-objective/SKILL.md` grows by about twenty tokens and stays under 2000.
