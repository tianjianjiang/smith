---
status: accepted
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-git-discard-forms — The guard also denies git forms that discard work, and truncate

In the context of the erase-guard, facing git commands that discard uncommitted work or stashed work and a program that empties a file, the decision is for denying `git reset --hard`, `git checkout` with a path after `--` or with `.` or with a force option, `git checkout HEAD «path»`, `git restore` unless it only unstages, `git stash drop`, `git stash clear` and `truncate` by command word, and against leaving them allowed and against denying every `git checkout`, to achieve the same undoable-only rule that already covers `rm` and `git clean -f`, accepting that a shell redirect and a move across file systems stay allowed.

**Context.** [2026-11-25-command-word-denial](2026-11-25-command-word-denial.md) denies by command word. `smith-undoable/SKILL.md` allows only a move or `/usr/bin/trash` as an eraser. Uncommitted changes that `git reset --hard` or `git checkout -- «path»` discards, and a stash that `git stash drop` removes, cannot be brought back; `truncate -s 0` empties a file the same way.

`git restore` and `git checkout HEAD «path»` discard uncommitted changes to a path the same way.

**Decision drivers.** Every operation must be undoable; change as little as can work; no new parser; a branch switch must stay allowed.

**Considered options.**

- Leave the forms allowed. Pro: no change. Con: the guard denies `git clean -f` and allows the same loss through `git reset --hard`.
- Deny the named forms by subcommand and argument shape. Pro: small, fits the existing git table, a branch switch stays allowed. Con: the forms not named stay allowed.
- Deny every `git reset`, `git checkout` and `git stash`. Pro: no shape logic. Con: denies branch switches, mixed resets and `git stash push`.

**Decision outcome.** Chosen option: deny the named forms. `git restore` is denied unless `--staged` (`-S`) is given without `--worktree` (`-W`), since that form only unstages. `git checkout HEAD «path»` is denied with or without `--`; `git checkout HEAD` alone and `git checkout -b «name» HEAD` stay allowed. Each denial follows the existing reading rules, so a value-taking option before the subcommand, such as `git -C «dir»`, does not hide the form.

**Consequences.** A redirect that empties a file (`: > «path»`) and a move across file systems stay allowed, and so do the `find -name -delete` over-denial and the `command -v rm` denial; `smith-ctx-claude/references/HOOKS.md` lists them under known limitations.
