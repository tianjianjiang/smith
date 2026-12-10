# smith-gh-pr review workflow wording — Spec

> The why is in `intent.md`; the order of work is in `plan.md`. The authoritative
> texts are `smith-gh-pr/references/REVIEW-WORKFLOW.md`, `smith-gh-pr/SKILL.md`
> and `smith-review/SKILL.md`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then. Each
scenario names the Proof command of `plan.md` that checks it.

## §low-severity-labels

**EARS**: Where the decide-and-proceed defaults of `REVIEW-WORKFLOW.md` treat a
low-severity finding, they shall name the labels Optional, Nit and FYI of
`smith-review/SKILL.md` step 0, and shall not name the labels Info or Nitpick.

**GWT**:
- Given `smith-gh-pr/references/REVIEW-WORKFLOW.md`
- When its decide-and-proceed defaults are read for the rule on a finding that needs no change
- Then the rule names "Optional, Nit or FYI" and the file holds no "Info/Nitpick"
- Check: Proof commands 1 and 2 of `plan.md`

## §pre-existing-exclusion

**EARS**: When a finding lies in code the branch diff does not change and the
change does not cause it, the auto-address workflow of `REVIEW-WORKFLOW.md` shall
report it as pre-existing with a follow-up citing its `path:line`, shall not fix
it in the change, and shall point to `smith-review/SKILL.md` "Review scope".

**GWT**:
- Given a verified finding in a file the branch does not touch, not caused by the change
- When the auto-address workflow is applied
- Then the finding is reported as pre-existing with a follow-up, and not fixed in the pull request
- Check: Proof command 3 of `plan.md`

## §ultrareview-command

**EARS**: The cloud deep-review sections of `REVIEW-WORKFLOW.md` and
`smith-gh-pr/SKILL.md` shall give `/code-review ultra` as the command, name
`/ultrareview` only as an alias, and cite https://code.claude.com/docs/en/ultrareview.

**GWT**:
- Given the sections titled "/code-review ultra — Cloud Deep-Review"
- When a reader looks for the command that starts the review
- Then they find `/code-review ultra`, `/ultrareview` named as an alias, and the official URL; no heading names `/ultrareview` as the command
- Check: Proof commands 4 to 6 of `plan.md`

## 2026-12-10: the subagent tool is named Agent

### §subagent-tool-name

**EARS**: `smith-gh-pr/references/REVIEW-WORKFLOW.md` shall name the tool that spawns a subagent `Agent` and shall not name it `Task`.

**GWT**:
- Given `smith-gh-pr/references/REVIEW-WORKFLOW.md`
- When it is searched for the phrase "Task tool"
- Then none is found, and the line that named the tool now says "Agent tool"
