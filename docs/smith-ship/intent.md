# smith-ship size signal — Intent

## Problem

`smith-ship/SKILL.md` "Decompose first" says to split work into logically and semantically atomic units, one branch and pull request each. It gives no signal for when a unit has grown too large to review. A change that is one logical unit by subject can still be too long for one reviewer to read with care.

Evidence of the cost of size:

- McBopomofo pull request #921 (`openvanilla/McBopomofo`) changed 8916 lines: 8916 added and 0 deleted, in 36 files. 2421 of them are in paths whose name contains "Test", and 6495 are not.
- McBopomofo pull request #934 changed 4986 lines: 1435 added and 3551 deleted, in 37 files. 1913 of them are in paths whose name contains "Test", and 3073 are not.
- Both stay above 400 lines when the test paths are left out. The split of test paths is a filename match, not a measurement of intent. Counts are from `gh api repos/openvanilla/McBopomofo/pulls/«number»/files`.
- smith's own last 100 merged pull requests, #389 to #496 (`gh pr list --state merged`, added plus deleted lines): median 185 changed lines, 86 at or under 400 and 14 over. A figure of about 400 therefore flags a minority of this repository's pull requests.

## Proposed outcome

`smith-ship/SKILL.md` "Decompose first" states one split signal: a unit of about 400 changed lines or more is split. It says how changed lines are counted. It cites its source.

The signal is read at decomposition, before a branch exists. It is not a block.

## Affected users and systems

- Anyone running `/smith-ship` and `/smith-ship stack`, and the agents that read `smith-ship/SKILL.md`.
- No script, hook or test reads the number.

## Constraints

- Source of the figure: the Cisco case study in Jason Cohen, *Best Kept Secrets of Peer Code Review* (SmartBear, 2006), chapter "Code Review at Cisco Systems", pp. 65-81 (https://static1.smartbear.co/support/media/resources/cc/book/best-kept-secrets-of-peer-code-review.pdf). On p. 80, reviews below 200 lines show a high defect rate, and no review above 250 lines showed more than 37 defects per 1000 lines. On p. 81 the author estimates that a reviewer will probably not review more than 300-400 lines before performance drops, because reviewers tire after about 60 minutes. The study covers 2500 reviews, 3.2 million lines and 50 developers, with SmartBear's own review tool (p. 65), and counts lines under inspection, not the lines of a git diff.
- Google's engineering practices page ("Small CLs", https://google.github.io/eng-practices/review/developer/small-cls.html) names 100 lines as usually reasonable and 1000 as usually too large, "up to the judgment of your reviewer". The agent-skills collection of Addy Osmani names about 100, 300 and 1000 lines. Neither cites a study for its figures. The repository owner chose the figure of the study.
- Test lines are counted. No exclusion rule is written, because no source states one.
- One rule, one sentence per case. The skill carries no example list.

## Open questions

None.

## Out of scope

- A script, hook or block that measures or enforces the size.
- Rules on the size of a file, a commit or a function.
- A wording test in the suite; `plan.md` "Proof" reads the lines instead.
- `smith-style/SKILL.md` and `smith-git/SKILL.md`, which already ask for one logical change per commit and stay as they are.
