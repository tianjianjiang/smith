# smith-gh-pr review workflow wording — Intent

## Problem

Three passages of `smith-gh-pr/references/REVIEW-WORKFLOW.md` disagree with the skills and the official documentation they point to.

- The decide-and-proceed defaults say "CodeRabbit finding is Info/Nitpick". `smith-review/SKILL.md` step 0 says a finding is labelled by the reviewer of the change, never by a tool's own label, and its scale is Critical, Required, Optional, Nit and FYI. CodeRabbit is also not run in this repository, so a rule keyed on its labels never fires.
- The auto-address workflow fixes every verified Critical or Required finding. `smith-review/SKILL.md` "Review scope" says a finding in code the branch does not change, and that the change does not cause, is reported as pre-existing with a follow-up, not fixed in the change. The workflow has no such exclusion, so an agent that follows it fixes unrelated code inside the pull request.
- The section "/ultrareview — Cloud Deep-Review" (and the section of the same name in `smith-gh-pr/SKILL.md`) presents `/ultrareview` as its own command. The official documentation, https://code.claude.com/docs/en/ultrareview (retrieved 2026-12-06), says: "The command is `/code-review ultra`. When ultrareview is available to your account, `/ultrareview` is an alias."

## Proposed outcome

- The default for a low-severity finding uses the labels of `smith-review` step 0 (Optional, Nit, FYI).
- The auto-address workflow states the pre-existing exclusion and points to `smith-review/SKILL.md` "Review scope".
- The cloud deep-review is documented under its command `/code-review ultra`, with `/ultrareview` named as an alias where the account has it.

## Affected users and systems

- Agents and people who read `smith-gh-pr/SKILL.md` and `smith-gh-pr/references/REVIEW-WORKFLOW.md` during `/smith-ship` and review monitoring.
- `smith-gh-pr/scripts/tests/` gains one test of the wording.

## Constraints

- Only `smith-gh-pr/` and these documents change.
- One home per rule: the exclusion is stated by `smith-review/SKILL.md`; the workflow points to it.
- The behaviour of the cloud command is taken from the official page, cited by URL with the retrieval date.

## Open questions

None.

## Out of scope

None of the three items was already done: at `origin/main` the line "CodeRabbit finding is Info/Nitpick" is present, the auto-address workflow has no pre-existing exclusion, and the section "/ultrareview — Cloud Deep-Review" documents the command as separate.

- A wording test of the three rules waits for the `verify-` tool of `docs/tools/test/plan.md`, stack three, step 6; a grep test of Markdown is not added meanwhile. The checks are Proof commands in `plan.md`.
- Found and not changed in this change, outside the three items: other facts in the ultrareview section differ from the retrieved page: the page says a review takes 5 to 15 minutes (the section says 5–10), the cost is "typically $5 to $25" (the section says ~$5–$20), the Ultra plan also has 3 free runs, and posting findings to a pull request is available from v2.1.227. They are outside the three reported items and are left unchanged.

## 2026-12-10: the subagent tool is named Agent

### Problem

The text of this skill names the tool that spawns a subagent in Claude Code by a name that the vendor's tools reference does not give it (https://code.claude.com/docs/en/tools-reference.md, retrieved 2026-12-10). A reader who looks for the tool by that name finds none.

### Proposed outcome

The text names the tool as the vendor's tools reference does.

### Affected users and systems

Agents and readers who follow this skill to start a subagent.

### Constraints

Only the tool name changes. A word that means a task list or an ordinary task stays.

### Open questions

None.

### Out of scope

Other places that name the tool, and the evaluation case prompt that holds a user's words and states no fact the skill must match.
