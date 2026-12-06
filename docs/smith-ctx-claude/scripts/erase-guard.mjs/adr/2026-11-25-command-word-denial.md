---
status: proposed
date: 2026-11-25
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-11-25-command-word-denial — The guard denies by command word and keeps one known false denial

In the context of a hook that must stop file-erasing Bash commands, facing the fact that a command cannot show whether what it erases exists elsewhere, the decision is for denying by the command word and flags, with `command -v rm` kept as a known false denial whose deny reason names `type «name»` and `which «name»`, and against judging the target file and against changing the shared tokenizer, to achieve a guard that is simple to reason about and to test, accepting that a lookup of an eraser is denied in some positions.

**Context.** `smith-ctx-claude/scripts/erase-guard.mjs` reads each simple command through `smith-git/scripts/lib/git-command-tokenizer.mjs`, which unwraps the `command` builtin before the hook sees it. A `command -v rm` that starts a command is therefore read as `rm`. The erase scan `smith-ctx-claude/scripts/tests/erasing-calls.test.sh` covers file erasers and git-level erasers, and its entry for `rework-census.test.sh` stays on `erasing-calls.allowlist`.

**Decision drivers.** One rule for every command; no erasing command (`smith-undoable/SKILL.md`); a deny reason that tells the agent what to do instead; the tokenizer is shared with other guards.

**Considered options.**

- Deny by command word and flags. Pro: decidable from the command alone, one test table. Con: denies a lookup such as `command -v rm` in some positions.
- Judge whether the target survives elsewhere. Pro: fewer denials. Con: the hook cannot know it.
- Change the tokenizer so that `command -v` is a lookup, not a call. Pro: removes the false denial. Con: changes a parser that other guards share, for one case that has a workaround.

**Decision outcome.** Chosen option: deny by command word and flags, and keep the `command -v rm` denial as a known limitation. The deny reason names `type «name»` and `which «name»` for a lookup; `smith-ctx-claude/references/HOOKS.md` lists the limitation.

**Consequences.** `command -v rm` that starts a command or a subshell is denied; after `if`, `then`, `do`, `while`, `!` or `{` it is allowed. A future change to the tokenizer would supersede this record.
