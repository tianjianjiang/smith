---
status: proposed
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-caused-findings — A finding the change causes is fixed in the change

In the context of the "Review scope" paragraph of `smith-review/SKILL.md`, the decision is for fixing in the change every Critical or Required finding that the change causes, in changed or unchanged code, and against deferring a finding as pre-existing only because its code is not in the branch diff, to achieve that a breakage the change introduces is never deferred, accepting that a fix may touch a file the branch otherwise leaves alone.

**Context.** The paragraph deferred every finding in unchanged code as pre-existing, while step 0 says a Critical finding is fixed whatever the definition of done says. A caller in an untouched file that the change breaks was covered by both.

**Decision drivers.** "Pre-existing" means present before the change; step 0 defines Critical as including something the change breaks.

**Considered options.**

- Split by cause: a finding the change causes is fixed in the change; one it did not cause is reported as pre-existing with a follow-up. Pro: matches the meaning of pre-existing and step 0. Con: needs a judgment of cause.
- Split by place only (current text). Pro: no judgment. Con: defers a breakage the change causes.
- Fix every finding wherever it is. Pro: simple. Con: widens each change beyond its subject.

**Decision outcome.** Chosen option: split by cause, because the place of the code does not tell whether the change is responsible. Finding closure in step 5 is unchanged.

**Consequences.** A reviewer states the cause when it labels a finding in unchanged code; a finding it cannot trace to the change stays pre-existing.
