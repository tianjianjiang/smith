---
status: accepted
date: 2026-12-08
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-08-comment-rule-asset — The comment rule ships as an optional ast-grep asset

In the context of checking generated code for comments, facing a hook that detects only full-line comments in 17 extensions, the decision is for shipping an ast-grep rule file as an optional asset beside the hook and against replacing the hook and against shipping nothing, to achieve a check that sees every comment, trailing and block ones included, accepting that nothing runs it by itself.

**Context.** `smith-standards/scripts/inline-comment-lint.mjs` counts full-line comments only, by design. The decided rule of [2026-12-08-comment-regeneration](2026-12-08-comment-regeneration.md) checks each finished block, which needs a check that parses comments.

**Decision drivers.** Least change to what runs today; a fixture proves each shipped language; no new requirement on a machine without the tool.

**Considered options.**

- Replace the hook with the rule. Pro: one check. Con: the hook runs without installing anything, and the rule does not.
- Ship the rule as an optional asset. Pro: the hook stays, and the rule is there for those who install the tool. Con: two checks.
- Ship nothing. Pro: no new file. Con: the decided check has no parser behind it.

**Decision outcome.** Chosen option: the optional asset. `smith-standards/scripts/inline-comment-lint.ast-grep.yml` holds one rule per language: JavaScript, Python, Bash and YAML, the four that have a fixture. A shebang is allowed, and so is a directive of the language's own tools (eslint, noqa, type, pragma, pyright, ruff, fmt, shellcheck). No hook and no CI job runs it. The skill text does not name the tool; the asset is found through `smith-standards/scripts/` and `smith-standards/references/HOOKS.md`, which gives the version, the languages and the optional status.

**Consequences.** The rule is tested by `tests/smith-standards/scripts/inline-comment-lint.ast-grep.sh` against fixtures it writes, and runs the tool through `npx` pinned to the tested version when it is not installed.
