---
status: accepted
date: 2026-12-22
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-22-readme-description — One description for the README and the repository page

In the context of a repository whose GitHub description ("AGENTS.md as dotfiles: Personal coding standards that follow you everywhere, Mr. Anderson.") differs from the opening of its README, facing two texts that say different things about the same repository, the decision is for one description, the paragraph under the quotation in the README, used also as the GitHub description, and against writing the two separately, to achieve one statement of what the repository is, accepting that a change of the paragraph is followed by a change of the GitHub description, which no check in the repository can make.

**Context.** The paragraph is one or two plain sentences of at most 160 characters. GitHub's documentation, searched on the pages about creating a repository and about READMEs and in the source of the documentation, states no maximum length for a repository description, so the paragraph is kept short enough for any limit that the edit form enforces.

**Decision drivers.** One source for the two places; a text short enough for a list of repositories; wording that names what the repository holds and where its guards run.

**Considered options.**

- One paragraph for both places. Pro: no drift between them. Con: the GitHub copy is updated by hand.
- Two separate texts. Pro: each fits its place. Con: they drift, as they do today.

**Decision outcome.** Chosen option: one paragraph, set on GitHub after the README merges.

**Consequences.** `tests/README.md.sh` checks the length and the shape of the paragraph in the README; the GitHub copy is outside the repository and is set by hand.
