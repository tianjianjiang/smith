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

## 2026-12-07: erased rules

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.
Each scenario is carried out by the Proof command of `plan.md` with the
same number.

### §agent-role-erased

**EARS**: `smith-ctx/SKILL.md` shall not contain the "Agent role" line.

**GWT**:
- Given `smith-ctx/SKILL.md`
- When Proof command 1 searches for "Agent role"
- Then it prints nothing

### §rules-bullets-erased

**EARS**: `smith-ctx/SKILL.md` shall not contain the two "Rules" bullets on
filtering and targeted reads, and shall keep the bullet on reusing context.

**GWT**:
- Given `smith-ctx/SKILL.md`
- When Proof command 2 searches for the two removed bullets and for the kept
  bullet
- Then it prints nothing for the removed bullets and one line for the kept one

### §serena-section-erased

**EARS**: `smith-ctx/SKILL.md` shall not contain a "Serena MCP Preference"
section, with its "Context savings" line, and `smith-serena/SKILL.md` shall still state the tool preference
order.

**GWT**:
- Given the two skill files
- When Proof command 3 searches for the heading and for the order
- Then the heading is absent from `smith-ctx` and the order is present in
  `smith-serena`

### §reference-and-ralph-erased

**EARS**: `smith-ctx/SKILL.md` shall not contain the "Reference format"
line, the "Ralph Loop Context Management" section or the link to
`smith-ctx-claude/SKILL.md`.

**GWT**:
- Given `smith-ctx/SKILL.md`
- When Proof command 4 searches for the three texts
- Then it prints nothing

### §in-band-item-erased

**EARS**: The numbered list of `smith-guidance/references/IN-BAND-PROGRESS.md`
shall have three items, numbered 1 to 3, and none shall tell the reader to
restate findings instead of pointing at tool output.

**GWT**:
- Given `smith-guidance/references/IN-BAND-PROGRESS.md`
- When Proof command 5 prints the numbered lines
- Then three items are printed, numbered 1, 2 and 3, and the search for
  "never point at tool output" prints nothing

## 2026-12-15: general rules only

Each scenario is carried out by the Proof command of the section of
`plan.md` dated 2026-12-15 with the same number. These requirements replace
§user-executes, the first-item clause of §handoff-lists (`- Raw tool
output`) and the "Platform Reference" clause of §suggestion-format above.

### §reply-lists-keep

**EARS**: `smith-ctx/SKILL.md` shall state that a reply that suggests a
context reset lists what the handoff keeps, and shall not state who executes
a reset.

**GWT**:
- Given `smith-ctx/SKILL.md`
- When Proof command 1 searches for the line, for "Only the user executes"
  and for "User executes command"
- Then it prints the line once and nothing for the other two

### §no-harness-name

**EARS**: `smith-ctx/SKILL.md` shall have no "Platform Reference" section and
shall name no harness.

**GWT**:
- Given `smith-ctx/SKILL.md`
- When Proof command 2 searches for "Platform Reference", `Claude`, `/clear`,
  `pi` as a word and `Orca`
- Then it prints nothing

### §verbose-output

**EARS**: The first item of the omit list of "Information Retention" shall be
`- Verbose tool output`.

**GWT**:
- Given `smith-ctx/SKILL.md`
- When Proof command 3 searches for `Verbose tool output` and `Raw tool output`
- Then it prints one line and nothing

### §claude-reset-actor

**EARS**: `smith-ctx-claude/SKILL.md` shall state, outside "Stop Hook (60%)",
that the user runs `/clear` unless the Stop hook's launcher starts a
successor, and that no launch happens when the profile cannot be shown to
stay the same.

**GWT**:
- Given `smith-ctx-claude/SKILL.md`
- When Proof command 4 searches for the paragraph and `git diff` is limited
  to the lines of that section
- Then the paragraph is found once and the section is unchanged

## 2026-12-17 — Delegation interactivity criterion

### §delegation-interactivity

**EARS**: `smith-ctx/SKILL.md` shall contain a section "Delegation
Interactivity" with one rule about checking whether a task may need the
user before delegating.

**GWT**:
- Given `smith-ctx/SKILL.md`
- When Proof command 5 searches for the section heading and the rule
- Then both are present once

### §delegation-interactivity-tokens

**EARS**: `smith-ctx/SKILL.md` with the new section shall not exceed 520
cl100k_base tokens.

**GWT**:
- Given `smith-ctx/SKILL.md`
- When Proof command 6 counts cl100k_base tokens
- Then the count is at most 520
