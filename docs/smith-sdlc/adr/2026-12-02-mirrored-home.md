---
status: accepted
date: 2026-12-02
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-02-mirrored-home — The SDLC documents of a subject live at its mirrored path

In the context of Stage 1 of `smith-sdlc/SKILL.md`, facing a home for `intent.md` that depends on the shape of the product (an `intent/` folder, a monorepo directory or an intent repository), the decision is that `intent.md`, like the other SDLC documents, lives at `docs/«mirrored path»/`, the mirrored path of its subject, and against the three product-shaped homes, to achieve one home that follows from the subject's path, accepting that an intent for a subject without a path of its own has to take the path of the nearest subject.

**Context.** The skill named three homes by product shape. The repository already keeps every `intent.md`, `spec.md`, `plan.md` and `adr/` at the mirrored path of the subject under `docs/`.

**Decision drivers.** The skill agrees with the repository; no path is invented; one rule for every SDLC document.

**Considered options.**

- An `intent/` folder in the product repo, a directory in a monorepo, or a dedicated intent repo.
- The mirrored path of the subject, `docs/«mirrored path»/`.

**Decision outcome.** Chosen option: the second, because the home follows from the subject and needs no judgement about the product's shape.

**Consequences.** The sentence of Stage 1 is replaced. No existing `intent.md` moves. A reader who looked for an `intent/` folder finds the document beside the subject's other SDLC documents.
