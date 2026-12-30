---
status: proposed
date: 2026-12-18
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-18-heredoc-guard — heredoc-guard blocks an empty or unterminated heredoc and never a complete one

In the context of agents that write files through a heredoc in the bash tool of pi and of Claude Code, facing a heredoc with an empty body that succeeds and writes nothing, the decision is for a guard named `heredoc-guard` that blocks a heredoc whose body holds no text or whose terminator line never appears, over a neutral core in `smith-git/scripts/lib/incomplete-heredocs.mjs` with one adapter per harness, and against a general rule that forbids heredocs and against blocking every heredoc, to achieve a block of the error that happened without losing the complete heredoc that both harnesses run safely, accepting that a heredoc whose body is wrong in another way is not caught.

**Context.** 26 recorded slips were an empty heredoc such as `cat > f.md <<EOF` followed directly by `EOF`, or `python3 - <<'X'` with an empty body; none hung. In the bash tool of pi and of Claude Code the command reaches the shell as one argument with stdin closed, so a complete heredoc runs and cannot wait for input; an unterminated one is not a hang there: bash warns that the here-document is delimited by end of file and takes the rest of the command as its body (shown by `tests/smith-git/scripts/lib/incomplete-heredocs.sh`).

**Decision drivers.** Block the error that happened and nothing else; the general skills name no harness; the shell is read once, by the shared scan; one file per guard, one adapter per harness.

**Considered options.**

- A general rule against heredocs. Pro: one sentence. Con: false in both harnesses, and it names none of the harm.
- A guard that blocks every heredoc. Pro: simple. Con: blocks the form that works.
- A guard on the empty or unterminated heredoc. Pro: matches the recorded error. Con: a body that is wrong in content passes.
- Home of the core: a new skill; `smith-removal`; `smith-git`. A new skill is more than one guard needs, and `smith-removal` is about irreversible actions. `smith-git` already holds the shell scan (`smith-git/scripts/lib/shell-scan.mjs`) the core extends, so it is imported from the same folder.

**Decision outcome.** Chosen option: the guard on the empty or unterminated heredoc, named `heredoc-guard` after what it guards as `erase-guard` and `branch-guard` are. A body counts as empty when it has no non-whitespace character. The scan of `shell-scan.mjs` finds the heredocs; no second shell parser is written. `<<<`, `<<` inside quotes or a comment, and a shift inside arithmetic are not heredocs. The pi adapter and the Claude Code adapter block with the reason of the core, which names the empty or unterminated heredoc and the fix.

**Consequences.** A complete heredoc is never blocked in either harness. `shell-scan.mjs` gains one export, `hereDocumentsIn`; its other exports are unchanged. A heredoc inside `bash -c '…'` text is not scanned. Registering the hook and installing the extension stay with the user's own configuration.
