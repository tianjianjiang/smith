---
status: accepted
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-stdin-shell-ask — A shell reading standard input asks when the command mentions gh

In the context of the external-write-guard, facing `echo "gh pr comment …" | sh` and a here-document fed to a shell, the decision is for asking when a segment is a shell reading standard input and the command mentions `gh`, and against parsing the piped text and against asking for every such shell, to achieve that a hidden `gh` write is not silent, accepting that a script file read by a shell stays unseen.

**Context.** The guard reads the command line. The text a shell reads from a pipe or here-document is data of another command, and a quoted here-document body is literal, so the guard cannot tell which words run.

**Decision drivers.** A denial too many stops ordinary work; a denial too few lets a write through unseen; no new parser; the change must be undoable.

**Considered options.**

- Leave it silent. Pro: no change. Con: a `gh` write behind a pipe passes unseen.
- Ask when a shell reads standard input and the command mentions `gh`. Pro: small, uses the existing unscannable path. Con: asks for a harmless mention.
- Ask for every shell reading standard input. Pro: no mention test. Con: asks for `curl … | sh`-style and `echo ls | sh` commands that have nothing to do with `gh`.

**Decision outcome.** Chosen option: ask when a shell reads standard input and the command mentions `gh`. The reason is the existing one for a command that could not be fully scanned.

**Consequences.** `sh script.sh` and `sh < script.sh` stay silent unless `gh` appears in the command. A mention of `gh` that is not a write costs one ask.
