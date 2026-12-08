---
status: accepted
date: 2026-12-08
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-08-pr-size-split-signal — Split a unit at about 400 changed lines

In the context of "Decompose first" in `smith-ship/SKILL.md`, the decision is for one split signal at about 400 changed lines, counted with `git diff --numstat` with tests included, and against about 1000 lines, no number, and a pair of lines, to achieve a figure that rests on a study of review and that most of this repository's pull requests already meet, accepting that the study measured lines under inspection and not a git diff.

**Context.** The skill asks for logically and semantically atomic units and gives no size at which a unit is too large to review. Pull requests #921 and #934 of McBopomofo changed 8916 and 4986 lines. Of smith's last 100 merged pull requests (#389 to #496), 86 changed 400 lines or fewer.

**Decision drivers.** A figure with a published study behind it; a figure that most existing pull requests meet; one rule with one counting command.

**Considered options.**

- About 400 changed lines or more is split (chosen). Pro: it rests on the Cisco case study of Cohen (pp. 80-81), which finds high defect rates below 200 lines and estimates that a reviewer tires after 300-400 lines. Con: the study counts lines under inspection in one product group.
- About 1000 changed lines or more is split. Pro: it is the figure of Google's engineering practices and of Osmani's heuristic. Con: neither cites a study, and it flags 2 of the 100 sampled pull requests where 400 flags 14.
- No number. Pro: nothing to defend. Con: the skill keeps no signal for a unit that has grown too large.
- Two lines, an acceptable size and a split size. Pro: it gives a grey zone. Con: the lower line has no source in the study and adds a second number to defend.

**Decision outcome.** Chosen option: about 400 changed lines or more is split, because it is the only option with a source that is a study, and its count is one command that includes tests.

**Consequences.** A test-heavy change reaches the figure sooner. The rule is a signal at decomposition, with no script, hook or block. A change of about 400 lines or more is decomposed into units before any branch exists.
