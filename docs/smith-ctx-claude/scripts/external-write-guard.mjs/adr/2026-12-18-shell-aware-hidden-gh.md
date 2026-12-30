---
status: proposed
date: 2026-12-18
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-18-shell-aware-hidden-gh — hidden-command tests read quoting and words

In the context of the external-write-guard asking for read-only commands that only look like a hidden `gh` write, facing a `$` before a closing single quote and the text `gh-pr` in a quoted argument, the decision is for reading `$'` as ANSI-C quoting only where the shell would, and for counting `gh` only as a word, and against a command word test for `gh` and against a new tokenizer, to achieve that false asks stop while every real hidden case keeps asking, accepting that a quote left open or a `gh` word in a harmless argument still asks.

**Context.** [2026-12-06-ansi-c-ask](2026-12-06-ansi-c-ask.md) and [2026-12-06-stdin-shell-ask](2026-12-06-stdin-shell-ask.md) are accepted: a real ANSI-C string, and a shell reading standard input, in a command that mentions `gh`, ask. Both tests read raw text. The shared tokenizer reads `$'gh'` as the word `$gh` and does not see the inside of `echo "gh pr comment 1" | sh` as a command.

**Decision drivers.** Keep every verdict for a real case; touch only the guard; use the shared tokenizer, add no tokenizer.

**Considered options.**

- Judge "runs `gh`" by a command word. Pro: matches how a command runs. Con: `echo "gh pr comment 1" | sh` and `$'gh' pr comment` have no `gh` command word, so both would go silent.
- A scan of the raw text that follows single quotes, escapes, double quotes, `$(…)`, backticks and comments, plus a `gh` word test. Pro: removes both false triggers and keeps both real cases. Con: a small scan beside the tokenizer.
- Decode ANSI-C strings. Pro: exact. Con: a new parser, already rejected by the earlier decision.

**Decision outcome.** Chosen option: the scan, in `smith-guidance/scripts/lib/ansi-c-quote.mjs`, which also re-reads the text after `sh`, `bash`, `zsh`, `ksh`, `dash` and `eval`, and counts a quote that never closes as ANSI-C; a `gh` word is `gh` not joined to a letter, a digit, `_` or `-`. When the tokenizer is missing or fails, the earlier text test stays.

**Consequences.** A command with a heredoc body holding an apostrophe, or a plain `gh` word in an argument beside a real ANSI-C string or a stdin shell, still costs one ask. The scan is a second reader of shell quoting; its cases live in the two external-write-guard tests.
