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

- Whether `smith-guidance/SKILL.md` keeps a one-line pointer to the new
  skill or loses the section entirely
  ([2026-12-16-guidance-section-removed](adr/2026-12-16-guidance-section-removed.md),
  status proposed).

## Out of scope

- Other places that say "in-band" without naming the removed file:
  `smith-ship/SKILL.md` ("State results in your own message (in-band); end
  with a `result:` line."), `smith-review/SKILL.md`, `smith-recon/SKILL.md`,
  `smith-tickets/SKILL.md`, `smith-gh-pr/references/REVIEW-WORKFLOW.md`.
  They restate the idea in their own context; none names the file.
- The dated sections of `docs/smith-ctx/` that name the removed file: they
  record what that change did at the time.
- Any rewording of the rules.
