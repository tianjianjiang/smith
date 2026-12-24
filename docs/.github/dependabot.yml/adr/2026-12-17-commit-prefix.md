---
status: superseded
date: 2026-12-17
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: ["2026-12-23-build-commit-prefix"]
---

# 2026-12-17-commit-prefix — Dependabot commits and titles start with ci

In the context of a repository whose commit subjects follow Conventional Commits, facing Dependabot's default title that starts with "Bump", the decision is `commit-message.prefix: "ci"`, and against the default title and against `include: scope`, to achieve a squash commit on `main` such as "ci: Bump actions/checkout from 7.0.1 to 7.0.2" that has a valid type, accepting that the capitalisation of the word after the prefix is Dependabot's own.

**Context.** `ci.yml` checks no commit message or title, so a Dependabot pull request passes CI with or without a prefix. The convention is in `smith-style`, where `ci` is one of the types, and the files Dependabot changes are CI configuration. GitHub's reference (https://docs.github.com/en/code-security/dependabot/working-with-dependabot/dependabot-options-reference) states: "Dependabot inserts a colon after the prefix before adding the main commit message when the value ends with a letter, number, closing parenthesis, or closing bracket." It also states that the prefix is limited to 50 characters. The pull request title is written from the commit message.

**Decision drivers.** A subject that follows the convention, the fewest keys, subjects of at most 72 characters.

**Considered options.**

- `prefix: "ci"`. Pro: a valid type, one key. Con: none known.
- No prefix. Pro: no key. Con: the squash commit on `main` has no type.
- `prefix: "ci"` with `include: "scope"`. Pro: a scope in the subject. Con: an extra key for no requirement.

**Decision outcome.** Chosen option: `prefix: "ci"`.

**Consequences.** A very long action name can push the subject past 72 characters, which is seen at the first such pull request. Removing the key restores Dependabot's default title.
