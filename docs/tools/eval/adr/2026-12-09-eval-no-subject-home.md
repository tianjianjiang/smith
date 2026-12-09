---
status: proposed
date: 2026-12-09
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-09-eval-no-subject-home — An evaluation with no single subject file sits in the folder of the design it serves

In the context of eight evaluations that probe Claude Code, Orca and T3 Code and evaluate no single file of this repository, facing the rule of [2026-12-09-evals-tree-one-runner](2026-12-09-evals-tree-one-runner.md) that an evaluation sits at the path of its subject, the decision is to put them in `evals/smith-ctx-claude/references/auto-context-reset/`, the folder of the design they gather evidence for, and against a new folder name for apps, to achieve a home that mirrors an existing path, accepting that the subject is a folder and not a file.

**Context.** `host-clear-reset`, `orca-clear-reset`, `orca-launch-variants`, `orca-session-reset-conditions`, `orca-terminal-identity`, `t3-fresh-context`, `chat-cli-sync` and `background-dispatch-fresh-session` measure how an app behaves; their findings feed `smith-ctx-claude/references/auto-context-reset/spec.md`.

**Decision drivers.** No invented path; the home is one folder; the design that uses the finding can be found from the evaluation.

**Considered options.**

- A folder named after each app. Pro: names the real subject. Con: invents a path that mirrors nothing.
- The folder of the design they serve. Pro: mirrors an existing folder. Con: the subject is a design, not a file.

**Decision outcome.** Chosen option: the folder of the design. Their records, hook fixtures and the README of the records sit beside them.

**Consequences.** An evaluation moves to another folder if it gains a single file as its subject.
