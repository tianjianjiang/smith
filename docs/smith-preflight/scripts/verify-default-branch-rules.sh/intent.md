# smith-preflight default-branch-rules probe — Intent

## Problem

The rules GitHub enforces on the default branch (no deletion, no history
rewrite, a pull request, signed commits, required status checks) are set
outside the repository. Nothing in `/smith-preflight` shows whether they
are still there, so a repository can lose one unnoticed, and two
repositories that should be protected alike cannot be compared without
opening the settings of each.

## Proposed outcome

`/smith-preflight` gains one machine check, `default-branch-rules`, that
asks GitHub which rules apply to the default branch of the repository it
runs in. It prints one verdict line that names the rules, `FAIL`s when a
required rule name is missing, and lists as notes the parameters whose value
differs from a recommended one. The rule `required_status_checks` is
required only while the default branch holds a CI workflow; a repository
without one gets a note instead, and the rule becomes required by itself
once a workflow lands. Running the check in each repository puts
the lines side by side.

## Affected users and systems

- Anyone who runs `/smith-preflight` in a repository on GitHub: one more
  verdict.
- `smith-preflight/SKILL.md`: a live-state line, a check entry, a check
  paragraph and a tool grant.

## Constraints

- The check reads the repository it runs in and no other, and holds no list
  of repositories.
- The check is about rule names; a value never fails it.
- It is read-only, needs no administrator token, and keeps no ruleset file,
  no Terraform and no shared checker action.
- It names no harness.

## Open questions

- A workflow file only approximates "has CI": a repository with only
  scheduled or release workflows reads as having CI, and CI that runs
  outside GitHub is missed.

## Out of scope

- Comparing values across repositories, or against a stored baseline.
- Reading the change history of a ruleset.
- Rules that apply to other branches or to tags.
- OpenSSF Scorecard.
