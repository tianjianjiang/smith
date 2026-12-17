# smith-review-claude — Intent

## Problem

`smith-review/SKILL.md`, the generic review loop, names tools, agents and settings that exist only in Claude Code: the receipt line of five tools, the toolkit agent rules, the `/code-review` skip list and the effort levels. `smith-review/scripts/lib/review-receipt.mjs` holds the same tool and agent names in code. A harness other than Claude Code reads a loop that is not its own, and a general skill carries harness words.

## Proposed outcome

- A member `smith-review-claude` holds the Claude Code tool names, the toolkit agent rules, the `/code-review` evidence rule and the effort usage, as `smith-ctx-claude` does for `smith-ctx`.
- `smith-review` keeps the loop: a receipt that names each review tool of the harness and whether it ran, `NA:«reason»`, no convergence until every applicable tool ran, completion evidence per tool.
- The receipt script keeps the generic checks; the tool list and agent rules come from the member's data file. Receipts of merged pull requests keep validating.
- The `NA:test-only` rule is dropped: the official pages give no list of paths that `/code-review` skips in a diff.

## Affected users and systems

- Anyone running `/smith-review` and `/smith-ship`, and the agents that read `smith-review/SKILL.md`.
- `smith-review/scripts/review-receipt.mjs` and, through it, `/smith-preflight` `review-converged`.
- The skill catalog and the README skill table.

## Constraints

- Moved text keeps its words; only connecting lines are new.
- A receipt that `origin/main` refuses in Claude Code does not start to pass there.
- Receipts of merged pull requests (390 to 398) are history and are not rewritten.
- `smith-review/references/intent.md` and `spec.md` stay where they are.

## Open questions

None.

## Out of scope

- A member for pi or another harness: a harness without a member names its own tools, in one sentence of `smith-review/SKILL.md`.
- Whether a higher effort level shows the diff it read: the official pages do not say, and the rule does not depend on it.
- Moving `smith-review/references/intent.md` and `spec.md`.
