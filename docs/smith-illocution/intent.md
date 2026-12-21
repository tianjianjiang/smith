# Intent: smith-illocution, the in-band progress rules

## Problem

Three rules say how an unattended run reports: state progress and results
in message text, end each turn with `result:`, `needs input:` or `failed:`,
and put large content in a file. They sit in
`smith-guidance/references/IN-BAND-PROGRESS.md`, a file that
`smith-guidance/SKILL.md` and `smith-subagents/SKILL.md` point to. They are
not context management and name no harness, so neither `smith-ctx` nor a
harness member of that family is their home, and a reference file of an
always-loaded skill does not trigger by itself.

## Proposed outcome

- A skill `smith-illocution` whose body holds the premise and the three
  rules with their words unchanged, and whose `description` names the one
  situation that loads it.
- `smith-guidance/references/IN-BAND-PROGRESS.md` is removed in the commit
  that adds the skill, so git history keeps it.
- No remaining line of `smith-guidance/SKILL.md` or
  `smith-subagents/SKILL.md` points to the removed file; `smith-subagents`
  points to the new skill.
- The catalog line of `README.md` lists the skill.

## Affected users and systems

- Every session, because `smith-guidance/SKILL.md` is always loaded and
  loses its "In-Band Progress" section.
- Sessions that spawn subagents, through `smith-subagents/SKILL.md`.
- The catalog of `README.md`.

## Constraints

- The premise and the three rules move with their words unchanged.
- A general skill names no harness command.
- The name and its source are decided in
  [2026-12-16-illocution-skill-name](adr/2026-12-16-illocution-skill-name.md).
- A new skill has behaviour and trigger cases under
  `evals/smith-illocution/SKILL.md/` (`smith-skills/SKILL.md`, "Quality
  Assurance for a Skill Change").

## Open questions

None.

## Out of scope

- Other places that say "in-band" without naming the removed file:
  `smith-ship/SKILL.md` ("State results in your own message (in-band); end
  with a `result:` line."), `smith-review/SKILL.md`, `smith-recon/SKILL.md`,
  `smith-tickets/SKILL.md`, `smith-gh-pr/references/REVIEW-WORKFLOW.md`.
  They restate the idea in their own context; none names the file.
- The dated sections of `docs/smith-ctx/` that name the removed file: they
  record what that change did at the time.
- Any rewording of the rules.

## 2026-12-21: rules for every message written for a reader

### Problem

A message drafted for the user to send, such as an email to an
administrative scrivener, repeated facts the recipient already held, asked
the same question twice, and cited an article number where plain words
should come first. The same faults reach reports to the user. The rules
against them live only in `smith-slack/SKILL.md`, in two lines that apply
to Slack drafts alone. `smith-illocution` covers only how an unattended run
reports.

### Proposed outcome

- `smith-illocution` covers every message written for a reader: drafts the
  user sends, reports to the user, and updates from async, background and
  agent runs. Its `description` triggers on each of the three.
- Three rules for every message: be concise and omit what the reader knows
  or was already asked, ask each question once, give plain words first and
  let a citation support them.
- `smith-standards/SKILL.md` (always loaded) holds one line that points to
  `smith-illocution`, because a skill loads by its `description` alone and
  an ordinary reply may not trigger it.
- `smith-slack/SKILL.md` points to `smith-illocution` for content and keeps
  its layout line.
- The in-band rules and their words stay as they are.

### Affected users and systems

- Every session, by one added line in `smith-standards/SKILL.md`.
- Sessions that draft a message for the user, in any channel.
- Sessions that draft Slack messages, through `smith-slack/SKILL.md`.
- The copy of the skill descriptions in `smith-ctx-claude/REFERENCE.md`.

### Constraints

- The in-band premise and its three rules keep their words.
- The always-loaded cost is one section of one line.
- A pointer to a whole skill without a selector is a locator and stays
  allowed (`smith-axiom-identifier/SKILL.md`, "Pointer").
- The decisions are in
  [2026-12-21-illocution-scope-widened](adr/2026-12-21-illocution-scope-widened.md)
  and
  [2026-12-21-message-rule-pointers](adr/2026-12-21-message-rule-pointers.md).

### Open questions

None.

### Out of scope

- Other skills that state how a message reads: `smith-tickets/SKILL.md`,
  `smith-gh-pr/SKILL.md`. They keep their own lines.
- The "Quote what you reply to" and blockquote lines of
  `smith-slack/SKILL.md`.
