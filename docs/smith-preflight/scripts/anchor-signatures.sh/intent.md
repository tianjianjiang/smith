# smith-preflight anchor-signatures probe grant — Intent

## Problem

`smith-preflight/SKILL.md` runs two scripts from its live-state lines:
`scripts/verify-review-receipt.sh` and `scripts/anchor-signatures.sh`. The
`allowed-tools` line grants both. Only the review receipt grant has a test
that fails when the grant disappears. The anchor-signatures grant has none,
and the file gives no reason for either grant. An earlier record called the
reason unverified: whether `allowed-tools` governs the `!` live-state lines
at all.

## Proposed outcome

- The question is answered from the Claude Code documentation, in this
  file, and `smith-preflight/SKILL.md` stays as it is.
- No ADR is written: the package answers a question of fact and keeps an
  existing grant, so no decision outlives the change.
- The anchor-signatures grant is covered by a test the same way the review
  receipt grant is.

## Affected users and systems

- Anyone who runs `/smith-preflight` in Claude Code: a missing grant aborts
  the whole invocation, not only one probe.
- `smith-preflight/SKILL.md` and
  `smith-preflight/scripts/tests/anchor-signatures.test.sh`.

## Constraints

- No grant is removed.
- The documentation answer is cited, not tested by running Claude Code.

## Answer

Yes, `allowed-tools` governs the `!` live-state lines, under conditions.
Source: the Claude Code skills documentation, section "Permission checks on
injected commands" (https://code.claude.com/docs/en/skills.md).

- Injected commands never prompt for permission while the skill renders.
  Outside auto mode, when a command's permission check returns anything
  other than allow, Claude Code aborts the invocation; `allowed-tools`
  pre-approves a command to keep it from aborting.
- A command that a deny or ask rule matches still aborts.
- `allowed-tools` is ignored when only managed permission rules apply
  (the documentation names this as "`allowed-tools` ignored this session"
  in `/status`).
- When the closest repository at or above the working directory looks
  bare, `allowed-tools` is ignored for a Bash command that contains `git`
  or that Claude Code cannot parse.
- In auto mode a command that would need approval does not abort the
  invocation; Claude runs it through the auto mode checks.

So the grant `Bash(sh *smith-preflight/scripts/anchor-signatures.sh*)` is
needed outside auto mode. The `git` lines of `smith-preflight/SKILL.md`
fall under the bare repository condition when it applies.

## Open questions

- Whether a subject with no decision still needs an ADR, given the
  instruction that each subject has intent, spec, ADR and plan. This
  package writes none; the owner has not answered.

## Out of scope

- The grant already exists: `smith-preflight/SKILL.md` has
  `Bash(sh *smith-preflight/scripts/anchor-signatures.sh*)` since commit
  3d0bf40f (#414), so no grant is added.
- Other `!` lines of the file (`git`, `gh`, `node`) are covered by the
  existing `Bash(git *)`, `Bash(gh *)`, `Bash(node *)` and
  `Bash(command -v *)` grants and are not changed.
