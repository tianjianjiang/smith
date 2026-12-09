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
