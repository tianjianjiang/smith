# smith-ctx wording of reset, scan and handoff — Spec (the contract)

> The why is in `intent.md`; the order of work and the Proof commands are in
> `plan.md`. The rules are in `smith-ctx/SKILL.md`. Each scenario names the
> Proof command of `plan.md` that carries it out.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.

## §user-executes

**EARS**: `smith-ctx/SKILL.md` shall state that only the user executes a
context reset and that a reply suggesting one lists what the handoff keeps,
and shall not use the role line "Agent RECOMMENDS".

**GWT**:
- Given `smith-ctx/SKILL.md`
- When Proof command 1 searches for the line and for "Agent RECOMMENDS"
- Then it prints the line once and nothing for "Agent RECOMMENDS"

## §metadata-scan

**EARS**: The first step of "Loading order" shall be
`1. **Metadata scan**: search file names and contents for locations before reading files`.

**GWT**:
- Given `smith-ctx/SKILL.md`
- When Proof command 2 searches for that line and for "Glob/Grep"
- Then it prints the line once and nothing for "Glob/Grep"

## §handoff-lists

**EARS**: "Information Retention" shall label its two lists
`**A handoff summary written before a context reset contains:**` and
`**A handoff summary written before a context reset omits:**`, and the first
item of the second list shall be `- Raw tool output`.

**GWT**:
- Given `smith-ctx/SKILL.md`
- When Proof command 3 searches for the two labels and the item, and for the
  old labels
- Then it prints each new line once and nothing for the old ones

## §suggestion-format

**EARS**: The suggestion template shall be introduced by `**Suggestion format:**`
and shall read `Context at «X»%. Suggested: context reset.` followed by
`Keep: «task», «files», «decisions», «todos»` on the next line. "Platform
Reference" of the same file shall keep stating the reset action of each
harness, so the template needs no pointer to a platform skill.

**GWT**:
- Given `smith-ctx/SKILL.md`
- When Proof command 4 prints the lines of the template and the "Reset
  action" check of Proof command 5 reads "Platform Reference"
- Then the template is those two lines under `**Suggestion format:**`, and
  "Platform Reference" still holds the line with `/clear`
