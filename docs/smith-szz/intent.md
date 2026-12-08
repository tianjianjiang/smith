# Intent: the rework census says what a fix pattern misses

## Problem

The rework census finds fix commits by matching their subject against
`--fix-pattern`. A repository whose fix subjects do not match the pattern
yields fewer fixes, so `share` can be lower than the rework the history holds.
`smith-maintainability-rework/SKILL.md` does not say this, so a reader can take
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

`smith-maintainability-rework/SKILL.md` states, in one general sentence under
"Definition", that a fix whose subject does not match `--fix-pattern` is not
found and that `share` can then be lower than the rework.

## Affected users and systems

- Readers of `smith-maintainability-rework/SKILL.md`.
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
