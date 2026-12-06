---
status: proposed
date: 2026-12-07
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-07-review-pr-agents — Name the agents in the review-pr receipt entry

In the context of the plugin-pass receipt that `/smith-preflight` reads, the decision is for writing the `pr-review-toolkit:review-pr` entry as `ran:«agent,…»` with `code-reviewer` always listed, and against the plain word `ran`, to achieve that a receipt cannot name the tool as run when only one agent ran or the reviewers were started by hand, accepting that a receipt stored with plain `ran` reads as incomplete.

**Context.** The validator in `smith-review/scripts/lib/review-receipt.mjs` accepted `pr-review-toolkit:review-pr ran` whatever had been started. The receipts of PRs #390 to #398 carry that line although five reviewers were spawned by hand, and the line of the receipt written for #328 said `ran` while only the code-reviewer agent had run.

**Decision drivers.** A missing signal is never a passing one; the least change that makes the entry checkable; the receipt line format stays one line of `·`-separated entries.

**Considered options.**

- Name the agents in the entry (`ran:code-reviewer,comment-analyzer`), known toolkit agents only, no empty or repeated name, `code-reviewer` required, `NA:«reason»` unchanged. Pro: the validator can check it. Con: a list of toolkit agents to keep, and old receipts read as incomplete.
- Keep plain `ran` and ask for a sentence of disclosure beside it. Pro: no validator change. Con: a sentence is not checked, so the gap stays.
- One receipt entry per agent. Pro: the same form for every entry. Con: a longer line and a new tool list to keep for each agent.

**Decision outcome.** Chosen option: name the agents in the entry, because it is the smallest change a script can check. Reviewers started by hand have no name in the list, so the receipt cannot mark them as this tool; the wording for those cases is not decided here.

**Consequences.** A receipt stored with plain `ran` reads as incomplete, so a branch reviewed before this lands needs its receipt recorded again. The list of toolkit agents in the validator is edited when the toolkit adds one. The toolkit's own `code-simplifier` agent is listed in this entry; the receipt's `code-simplifier` entry is the separate `code-simplifier:code-simplifier` plugin.
