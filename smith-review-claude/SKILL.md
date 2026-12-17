---
name: smith-review-claude
description: Claude Code review tools, receipt entries and effort for the review loop. Use when running /smith-review in Claude Code, or writing its review receipt there.
---

# Claude Code review tools

**Prerequisites:** @smith-review/SKILL.md

The tools of the receipt in Claude Code, in this order:
`coderabbit [ran/NA] · /code-review [ran/NA] · pr-review-toolkit:review-pr
[ran:«agents»/NA] · security-review [ran/NA] · code-simplifier [ran/NA]`.
`smith-review-claude/review-tools.json` lists them for the receipt script.

Mark `coderabbit` `ran` only on the evidence `@smith-gh-pr` "CodeRabbit fails
OPEN" defines: a completed status over a non-empty file list. For
`/code-review`, `(none)` is its completion evidence.

Mark `pr-review-toolkit:review-pr` by the agents that ran, never by the tool
name alone: `pr-review-toolkit:review-pr ran:code-reviewer,comment-analyzer,pr-test-analyzer`.
Every agent the diff calls for is listed (comment-analyzer for any text
change, pr-test-analyzer for any test change, silent-failure-hunter for error
handling, type-design-analyzer for new types, code-reviewer always), or the
line carries `NA:«reason»`. One agent is not the tool. The toolkit's own
code-simplifier agent, when it ran, is listed here; the receipt's
`code-simplifier` entry is the separate `code-simplifier:code-simplifier`
plugin.

Marshal, besides the smith skills of `@smith-review/SKILL.md`:
- Claude Code bundled skill: `/code-review`.
- Claude Code plugins and subagents: `/review-pr` (pr-review-toolkit; its
  applicable agents), CodeRabbit, `code-simplifier:code-simplifier`, and relevant
  reviewer subagents.

Step 2 includes `/review-pr` with every agent the diff calls for (the agent
rule above), a docs-only diff included.

**Effort level in iterative reviews**: Use LOW effort for all convergence rounds:
- `/code-review low` — quick check sufficient for iterative rounds
- For `pr-review-toolkit:review-pr`, include "use low effort level" in the
  subagent spawn prompt for consistency
- Rationale: shallow levels return fast, high-confidence findings; deep effort
  reserved for single-pass pre-merge reviews
- Before final merge: consider one HIGH/MAX effort pass for thorough verification
