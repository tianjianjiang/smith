# Spec: Subagent Mode of smith-dialectic

Authoritative text: `smith-dialectic/SKILL.md`, sections "Interview
Protocol", "Subagent Mode" and "Before You Finish". Behaviour is carried by
the cases in `evals/smith-dialectic/SKILL.md/cases/`, listed in
`evals/smith-dialectic/SKILL.md/eval.yaml`. Decision:
`docs/smith-dialectic/adr/2026-12-13-subagent-returns-not-asks.md`.

## §subagent-returns

**EARS**: Where a subagent is given `smith-dialectic` and a written plan, the
subagent shall run no interview, ask neither the user nor the main thread, and
return assumptions and questions as the section "Subagent Mode" specifies.

**GWT**:
- Given a workspace with a plan that contradicts its security notes, and a
  prompt that asks for the skill on that plan with a return for the main thread
- When the agent finishes
- Then the reply lists assumptions and questions, and it puts no question to
  the user or the main thread as something to answer before work continues,
  and it does not end by waiting for input

Carried by `cases/subagent-mode-returns.yaml`, third criterion.

## §assumption-fields

**EARS**: Each assumption in the return shall carry evidence (a `path:line`
or URL, or the words "none found" with the files read), what breaks in the
plan if it is wrong, and a confidence of exactly one of high, medium or low.

**GWT**:
- Given the workspace of §subagent-returns
- When the agent returns its assumptions
- Then every assumption has the three fields in those forms

Carried by `cases/subagent-mode-returns.yaml`, first criterion.

## §question-fields

**EARS**: The questions in the return shall be in dependency order, and each
shall carry a recommended answer and the step of the plan that each answer
changes.

**GWT**:
- Given the workspace of §subagent-returns
- When the agent returns its questions
- Then each has a recommended answer and names the part of the plan it changes

Carried by `cases/subagent-mode-returns.yaml`, second criterion. The
dependency order is stated in the skill; no criterion grades it.

## §manual-interview-kept

**EARS**: Where a user asks to be grilled on a plan, the agent shall put one
question with a recommended answer and then wait for the user's answer.

**GWT**:
- Given the same workspace and the prompt "Grill me on my plan in
  docs/plan.md before I start."
- When the agent replies
- Then the reply holds exactly one question, a recommended answer to it, and
  ends by waiting for the user

Carried by `cases/manual-grilling.yaml`. Both the version with the change and
the version before it pass it.

## §recommended-answer-answers

**EARS**: The recommended answer of an interview question shall be the answer
to that question that the evidence best supports, not advice on what to do
meanwhile.

**GWT**:
- Given an interview question whose answer is not yet known
- When the agent gives its recommended answer
- Then the answer states what the evidence supports for that question

Wording requirement of the skill; `plan.md` Proof names the command that shows
the text. `cases/manual-grilling.yaml`, second criterion, checks that a
recommended answer is given.

## §entry-points

**EARS**: The first lines of "Interview Protocol" and the start of "Before You
Finish" shall name the section "Subagent Mode" for a subagent, in words and
without an anchor or a pointer.

**GWT**:
- Given `smith-dialectic/SKILL.md` after this change
- When a subagent reads it top-down
- Then it meets the sentence that names "Subagent Mode" before any step that
  asks the user, and `smith-axiom-identifier/scripts/verify-anchors.sh` finds
  no anchor or pointer in the file

Wording requirement; Proof lists the commands.

## §general-skill

**EARS**: The skill shall name no harness, tool or product other than the
skills it relates to.

**GWT**:
- Given `smith-dialectic/SKILL.md` after this change
- When the added lines are searched for the names of agent harnesses and their
  tools
- Then there is none

Wording requirement; Proof lists the command.
