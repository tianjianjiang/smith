---
status: accepted
date: 2026-12-23
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-6"]
reviewers: []
supersedes: ["2026-12-17-commit-prefix"]
superseded-by: []
---

# 2026-12-23-build-commit-prefix — Dependabot commits and titles start with build

In the context of a repository whose commit subjects follow Conventional Commits, facing Dependabot pull requests that always upgrade dependencies, the decision is `commit-message.prefix: "build"`, and against `ci`, to achieve a type that names a dependency upgrade, accepting that an upgrade of an action used only by CI is also typed `build`.

**Context.** [2026-12-17-commit-prefix](2026-12-17-commit-prefix.md) chose `ci` because the files Dependabot changes are CI configuration. The owner ruled on 2026-12-23 that Dependabot pull requests are typed `build`, because each one upgrades a dependency. `smith-style` lists `build` among the types. The way Dependabot joins the prefix and the message is as the earlier record states.

**Decision drivers.** A type that names what the change does, a subject that follows the convention, one key.

**Considered options.**

- `prefix: "build"`. Pro: a valid type that names a dependency upgrade. Con: the changed files are CI configuration.
- `prefix: "ci"`. Pro: it names the changed files. Con: it does not name the dependency upgrade.

**Decision outcome.** Chosen option: `prefix: "build"`.

**Consequences.** Dependabot commits and titles start with `build:`. The file keeps one `prefix` key and no `include`.
