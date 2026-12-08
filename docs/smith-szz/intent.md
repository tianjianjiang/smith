# Intent: the rework census says what a fix pattern misses

## Problem

The rework census finds fix commits by matching their subject against
`--fix-pattern`. A repository whose fix subjects do not match the pattern
yields fewer fixes, so `share` can be lower than the rework the history holds.
`smith-szz/SKILL.md` does not say this, so a reader can take
a low `share` as low rework.

Evidence from one repository, McBopomofo
(https://github.com/openvanilla/McBopomofo), measured with
`--fix-pattern '^(Fix|fix)\b'` and `--ext .swift --ext .mm`:

- Full history: 1,983 commits, 575 candidates, 229 fixes, `share` 0.085.
- `abf95dd..HEAD` (`abf95ddc944a05e8542e8f123b7d9363c2fb8199` to the head
  `d2ab27f4cb637307ec19cb0ac0ec04c8869f5439`): 4 candidates, `share` 0.
- In the same window, 2,552 of the 4,961 lines that commit
  `1a50703c1ab4951add88c7b10fe176120dcf94b8` added to
  `Packages/CandidateKit/Sources/CandidateKit` still stood at
  `d2ab27f4cb637307ec19cb0ac0ec04c8869f5439` (`git blame -w`). Another count
  with plain `git blame` on `.swift` files gave 2,513.
- A commit titled "A few fix to PR #959 (#962)"
  (`108b99dc6335eb9f9421cea420369ec9c65c9c90`) rewrites earlier work and
  matches no pattern anchored at the start of the subject.

These figures come from an earlier analysis of that repository, not from a
rerun for this change. Survival (lines still standing) and `share` (commits
rewritten by a later fix) measure different things, so the 2,552 of 4,961 is
not a rework figure.

The default pattern is `^fix(\([^)]*\))?!?:` (case-sensitive), which also
matches only subjects in the Conventional Commits form.

## Proposed outcome

`smith-szz/SKILL.md` states, in one general sentence under
"Definition", that a fix whose subject does not match `--fix-pattern` is not
found and that `share` can then be lower than the rework.

## Affected users and systems

- Readers of `smith-szz/SKILL.md`.
- No script, test or default changes.

## Constraints

- The sentence names no repository, figure or commit; the evidence stays in
  this document.
- The default `--fix-pattern` stays as it is, so runs stay comparable with
  earlier ones.

## Open questions

None.

## Out of scope

- A survival mode of the census (counting lines that stand instead of commits
  that a fix rewrote). The owner has not ruled on it.
- Changing the default `--fix-pattern`.
- Any threshold.

# Intent (2026-12-08): the skill is named smith-szz

## Problem

The skill is named `smith-maintainability-rework`. The name places it in the
`smith-maintainability` family, whose root groups signals that are judged
against an outcome, while the census is that outcome. The name also uses
"rework", the term DORA gives to a different metric, which the skill text has
to disclaim. The skill already calls itself an SZZ variant, after the
algorithm of Śliwerski, Zimmermann and Zeller (2005).

## Proposed outcome

The skill is named `smith-szz`: its folder, its `name` field and its slash
command. The root `smith-maintainability` has no member skill and stays the
skill of shared rules for signals; the census is listed there under
"Related". Every current pointer to the old name follows. The meaning of every
rule stays.

## Affected users and systems

- Users of the slash command, which changes from
  `/smith-maintainability-rework` to `/smith-szz`.
- `smith-szz/`, `smith-maintainability/SKILL.md`, `smith-sdlc/SKILL.md`,
  `README.md`, `smith-ctx-claude/REFERENCE.md`,
  `smith-ctx-claude/skill-triggers.json`, the allowlist
  `smith-ctx-claude/scripts/tests/erasing-calls.allowlist`,
  `tests/smith-szz/`, `docs/smith-szz/` and `docs/test-tooling/layout/plan.md`.

## Constraints

- The files `rework-census.mjs` and `rework-census.sh` keep their names: the
  census still reports a rework share.
- Dated history lines that record what happened under the old name stay as
  written: the commit subjects listed in `plan.md`.
- The scope line of `smith-maintainability/SKILL.md` about future
  `smith-maintainability-*` members stays.

## Open questions

None.

## Out of scope

- Updating the status of the naming records
  `docs/smith-skills/adr/2026-12-03-hierarchical-names.md` and
  `docs/smith-skills/adr/2026-12-06-family-roots-and-scope.md`.
- Renaming the census script or its test.
- Any change to what the census measures or reports.
