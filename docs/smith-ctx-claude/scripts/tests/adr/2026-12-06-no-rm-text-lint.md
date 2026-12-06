---
status: proposed
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-no-rm-text-lint — No test scans skill text for rm

In the context of Markdown skill text that could tell an agent to run `rm`, facing three options (a heuristic lint, an allowlist that flags every `rm` word, no lint), the decision is to add no lint, and against the heuristic and the allowlist, to achieve no change that must be maintained for a case that does not occur, accepting that a future instruction to run `rm` in skill text is caught when the call runs and not when the text is written.

**Context.** `erasing-calls.test.sh` scans code files and `erase-guard.mjs` denies `rm` calls at run time. At `origin/main` a heuristic over all tracked Markdown flags one line, step 28 of `smith-ctx-claude/references/HOOKS.md`, which runs `rm probe.txt` to confirm the denial. `docs/smith-ctx-claude/scripts/tests/erasing-calls.test.sh/intent.md` already leaves Markdown unscanned for the same reason: the lines are examples.

**Decision drivers.** The least change that can be undone; no failing check on a correct line; no allowlist line for each example.

**Considered options.**

- Heuristic lint with a stated limit. Pro: catches a plain instruction. Con: it flags the guard probe at once and any pattern can be avoided by rewording.
- Allowlist that flags every `rm` word. Pro: no miss. Con: every prose mention needs an entry.
- No lint. Pro: no change; a lint can be added later. Con: nothing warns at write time.

**Decision outcome.** Chosen option: no lint, because the only line a heuristic finds is a correct one and the run-time guard already denies the call.

**Consequences.** No test or file is added. Whether to scan skill text stays open (`intent.md`). Taken without a ruling of the owner on this decision.
