---
status: accepted
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-scan-git-ref-erasers — The erase scan also counts git checkout -f and ., tag -d and update-ref -d

In the context of the erase scan over tracked code, facing git forms that discard work or a ref and that the scan lets through, the decision is for adding `git checkout` with `-f`, `--force` or `.`, `git checkout HEAD «path»`, `git restore`, `git tag -d` and `git update-ref -d` to the erasing pattern, and against also adding Markdown and JSON files, a redirect that empties a file, a move across devices and `truncate`, to achieve the same coverage as the guard has for `checkout` forms and for the refs the scan already covers through `git branch -D`, accepting that the forms left out stay unscanned.

**Context.** The scan in `smith-ctx-claude/scripts/tests/erasing-calls.test.sh` covers `git reset --hard`, `git checkout --`, `git stash drop` and `git branch -D`. `git checkout -f` and `git checkout .` discard uncommitted changes the same way, and the guard denies them (`docs/smith-ctx-claude/scripts/erase-guard.mjs/adr/2026-12-06-git-discard-forms.md`). `git tag -d` and `git update-ref -d` delete a ref as `git branch -D` does. No tracked Markdown or JSON file holds a command a hook runs. `git restore` and `git checkout HEAD «path»` are denied by the guard in the same record; a redirect and a move across devices stay allowed.

**Decision drivers.** Every operation must be undoable; change as little as can work; the scan must not call a branch switch erasing; an open question stays open.

**Considered options.**

- Add only the forms the guard already denies (`checkout -f`, `checkout .`). Pro: follows a decision that exists. Con: leaves ref deletion unscanned.
- Add those, `tag -d` and `update-ref -d`. Pro: one pattern for every named loss; each has a planted case. Con: a few more allowlist lines.
- Also scan Markdown and JSON. Pro: widest. Con: Markdown is prose and examples, so each line needs an allowlist entry.

**Decision outcome.** Chosen option: add the forms the guard denies, including `git restore` and `git checkout HEAD «path»`, `tag -d` and `update-ref -d`. Planted cases pin each form and the near forms that stay ignored.

**Consequences.** The allowlist gains two entries, for lines of `smith-git/scripts/tests/branch-name-guard.test.sh` that feed the hook a `git checkout -f` command. A tracked call of `git restore` or `git checkout HEAD «path»` is flagged unless the allowlist covers it with a reason.
