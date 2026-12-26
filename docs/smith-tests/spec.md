# Descriptive and meaningful phrases, DAMP, over DRY in smith-tests — Spec (the contract)

> The why is in `intent.md`; the order of work is in `plan.md`; the
> decision is in `adr/`. The rule lives in "CRITICAL" of
> `smith-tests/SKILL.md`. Each scenario is carried out by the matching
> command under "Proof" in `plan.md`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.

## §damp-rule

**EARS**: The "CRITICAL" list of `smith-tests/SKILL.md` shall hold one
bullet, on one line, that begins `In tests prefer descriptive and
meaningful phrases (DAMP) over DRY:` and is worded exactly as the
decision outcome of `adr/2026-12-06-damp-over-dry.md`.

**GWT**:
- Given `smith-tests/SKILL.md`
- When the lines that begin `- In tests prefer descriptive and meaningful
  phrases (DAMP) over DRY:` are counted
- Then the count is 1

## §wording-exact

**EARS**: The DAMP bullet shall equal the wording of the ADR decision
outcome, with DAMP expanded at its first use.

**GWT**:
- Given the DAMP bullet and the quoted rule in the ADR
- When the two are compared
- Then they are the same sentence

## §tests-only

**EARS**: The exception shall live in `smith-tests/SKILL.md` only, and the
skill shall not cover evaluations.

**GWT**:
- Given `smith-principles/SKILL.md` and `smith-tests/SKILL.md`
- When they are searched for DAMP
- Then only `smith-tests/SKILL.md` matches, and the DAMP bullet holds no
  word "evaluation" or "eval"

## 2026-12-10: the subagent tool is named Agent

### §subagent-tool-name

**EARS**: `smith-tests/SKILL.md` shall name the tool that spawns a subagent `Agent` and shall not name it `Task`.

**GWT**:
- Given `smith-tests/SKILL.md`
- When it is searched for the phrase "Task tool"
- Then none is found, and the line that named the tool now says "Agent tool"

## 2026-12-09: loops point to the objective anchors

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then. The
anchors are in `smith-axiom-objective/SKILL.md`; each scenario is carried
out by the matching command under "Proof" in `plan.md`.

### §tests-pointer

**EARS**: The "Test-and-Fix Loop" section of `smith-tests/SKILL.md`
shall point to the `objective-specification` and `stopping-rule` anchors
and shall not say "iterate until".

**GWT**:
- Given `smith-tests/SKILL.md`
- When it is searched for `objective-specification-v0.2.0`, for
  `stopping-rule-v0.3.0` and for `iterate until`
- Then the first two match and the third does not

### §validation-pointer

**EARS**: The "Debugging Loop" section of `smith-validation/SKILL.md`
shall point to the same two anchors and shall not say "iterate until".

**GWT**:
- Given `smith-validation/SKILL.md`
- When it is searched for `objective-specification-v0.2.0`, for
  `stopping-rule-v0.3.0` and for `iterate until`
- Then the first two match and the third does not

### §own-criterion

**EARS**: The "Test-and-Fix Loop" section of `smith-tests/SKILL.md` shall
state that its own criterion is that every test passes, and the "Debugging
Loop" section of `smith-validation/SKILL.md` that its own criterion is that
the root cause is found, each after the pointer to the stopping rule.

**GWT**:
- Given the two files
- When they are searched for `its own criterion is that every test passes`
  and `its own criterion is that the root cause is found`
- Then each phrase matches once, in its own file

### §loop-wording

**EARS**: The sections of `smith-tests/SKILL.md` and
`smith-validation/SKILL.md` that point to the anchors shall be headed
"Test-and-Fix Loop" and "Debugging Loop" and shall name no Ralph and no
`<promise>` output.

**GWT**:
- Given the two files
- When each is searched for `Ralph` and for `<promise>`
- Then neither matches

### §checkpoint-pointer

**EARS**: Item 5 of `smith-checkpoint/SKILL.md` shall point to the
`objective-specification` anchor for the expected answers and to the
`stopping-rule` anchor for the end of the rounds, and shall keep what one
round is and the void rule. It shall state its own limit, which differs
from the default of the stopping rule: three valid rounds, and five in all.

**GWT**:
- Given `smith-checkpoint/SKILL.md`
- When it is searched for `objective-specification-v0.2.0`,
  `stopping-rule-v0.3.0`, `the rounds end with a round` and
  `the round limit is`
- Then the first and second match and the third and fourth do not

### §notice-line

**EARS**: Each of the three files shall carry the line `Pointers in this
file need the smith-axiom skills; if one is not loaded, stop and ask the
user.` once, above its first pointer.

**GWT**:
- Given the three files
- When the lines equal to that notice are counted in each
- Then each count is 1 and the notice is on an earlier line than the first
  `smith-axiom-objective` pointer

### §anchors-resolve

**EARS**: Every pointer shall name an anchor whose hash matches its
section.

**GWT**:
- Given the repository
- When `smith-axiom-identifier/scripts/verify-anchors.sh` runs
- Then it exits 0

### §untouched

**EARS**: `smith-guidance`, `smith-sdlc` and `smith-ralph` shall not
change; `smith-review/SKILL.md` and `smith-axiom-objective/SKILL.md` shall
change only by the `stopping-rule` anchor and the pointers to it; no script
shall change.

**GWT**:
- Given the diff of the branch against its merge base with `origin/main`
- When its paths are listed
- Then none lies under the first three folders, none ends in `.sh`, `.mjs`
  or `.py`, and the two named files are the only ones under
  `smith-review` and `smith-axiom-objective`
