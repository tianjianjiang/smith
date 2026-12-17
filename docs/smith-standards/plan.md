# Plan: smith-standards locator pointer (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-standards/SKILL.md`: the notice line and the locator bullet.
- the test of the locator pointer: new, run by `tools/test/run.sh`;
  replaced by Proof commands on 2026-12-16.
- `docs/smith-standards/`: these documents. No ADR: the change takes no
  decision that outlives it.

## Order of work

1. `docs(smith-standards): add intent, spec and plan for the locator pointer`.
2. `docs(smith-standards): point the locator rule to the identifier skill`:
   the test, seen failing first, then the rule text, in one commit because
   the test checks the rule's text.

## Risks

- A later change of the `Locator` section changes its hash; the anchor
  check then fails until the pointer is updated (`smith-axiom-identifier/SKILL.md`,
  "Before You Finish").
- The test pins the bullet's wording, so a rewording changes the test in
  the same commit.

## Proof

- the test of the locator pointer failed before the change, naming each unmet
  requirement, and printed `PASS: locator-pointer` after it; its checks are
  the Proof of 2026-12-16.
- `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0.
- `sh tools/test/run.sh --all` prints `ALL PASS`.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-07: erase two rules and reword three

### Files that change

- `smith-standards/SKILL.md`: two lines erased, three lines reworded.
- `smith-standards/scripts/inline-comment-lint.mjs`: the advisory reminder,
  which still printed the erased line, matches the new rule.
- `docs/smith-standards/`: these documents. No ADR: the erasures and
  rewrites take no decision that outlives them.

### Order of work

1. `docs(smith-standards): add intent, spec and plan for rule edits`.
2. `docs(smith-standards): erase two rules and reword three`: the Proof
   commands are run at `origin/main` first and show the old text.
3. `fix(smith-standards): match the comment reminder to the rule`: a
   separate concern in a script.

### Risks

- The closing checklist of the file still says "Zero inline comments - code
  is self-explanatory"; it stays true after the change.
- The short-form section is rewritten by a later change; the sentence added
  here may move with it.
- No test pins the wording; the Proof commands are run by hand.

### Proof

Run in the repository root.

1. `git grep -n -i 'blank lines' -- smith-standards/SKILL.md` prints
   nothing.
2. `git grep -n 'Code must be self-documenting' -- smith-standards/SKILL.md`
   prints nothing; `git grep -n -c -F 'Add no inline comments to code' -- smith-standards/SKILL.md`
   prints `smith-standards/SKILL.md:1`.
Proofs 3, 4 and 6 are superseded by the 2026-12-08 section.
3. `git grep -n -F -e 'Code that would need an inline comment is changed by naming or extraction instead' -e 'When neither works, the reply asks the user how to make the code self-explanatory' -- smith-standards/SKILL.md`
   prints two lines; `git grep -n 'seems to need' -- smith-standards/SKILL.md`
   prints nothing.
4. `git grep -n -F 'Names follow the naming conventions of their language and state what the named thing holds or does' -- smith-standards/SKILL.md`
   prints one line; `git grep -n 'Use descriptive names' -- smith-standards/SKILL.md`
   prints nothing.
5. `git grep -n -F 'Before an output is shown, every short form and code in it is checked against the rules of this section.' -- smith-standards/SKILL.md`
   prints one line; `git grep -n 'rather than from memory' -- smith-standards/SKILL.md`
   prints nothing.
6. `git grep -n 'self-documenting' -- smith-standards/scripts/inline-comment-lint.mjs`
   prints nothing;
   `git grep -c -F 'Code that would need an inline comment is changed by naming or extraction instead' -- smith-standards/scripts/inline-comment-lint.mjs`
   and
   `git grep -c -F 'When neither works, the reply asks the user how to make the code self-explanatory' -- smith-standards/scripts/inline-comment-lint.mjs`
   each print `smith-standards/scripts/inline-comment-lint.mjs:1`;
   `sh tests/smith-standards/scripts/inline-comment-lint.sh` exits 0.
7. `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0 and
   `GITHUB_REPOSITORY=tianjianjiang/smith sh smith-preflight/scripts/anchor-signatures.sh`
   prints `anchor-signatures PASS`.

### Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-07: one unit for short forms and coined terms

### Files that change

- `smith-standards/SKILL.md`: the section "Acronym and Shorthand Expansion"
  and one line of the closing checklist.
- `smith-ctx-claude/scripts/coined-shorthand-lint.mjs`: its reminder cites
  the erased rule on index codes and now states the remaining rule.
- `smith-ctx-claude/references/HOOKS.md`: the entry of that script says the
  same and is reworded.
- `docs/smith-standards/`: these documents. No ADR: the unit is a decision
  the owner already took.

### Order of work

1. `docs(smith-standards): add intent, spec and plan for the short-form unit`.
2. `docs(smith-standards): replace four short-form rules with one unit`.
3. `fix(smith-ctx-claude): name the remaining rule in the coined-term hook`:
   another skill's files, one concern.

### Risks

- No assertion of `tests/smith-ctx-claude/scripts/coined-shorthand-lint.sh`
  pins the reminder text (it matches only the hook's name), so the reword
  cannot break it; Proof command 6 runs it.
- No test pins the wording; the Proof commands are run by hand.

### Proof

Run in the repository root.

1. `git grep -n -F 'Each short form is introduced in the same output at its first use: full' -- smith-standards/SKILL.md`
   prints one line; `git grep -n 'Expand every short form you introduced' -- smith-standards/SKILL.md`
   prints nothing.
2. `git grep -n -F 'Outputs include drafts and diagrams inside a reply' -- smith-standards/SKILL.md`
   prints one line; `git grep -n 'These rules cover every output' -- smith-standards/SKILL.md`
   prints nothing.
3. `git grep -n -F 'A term the field or the team already uses is used instead of a coined one.' -- smith-standards/SKILL.md`
   prints one line; `git grep -n 'internal index codes' -- smith-standards/SKILL.md`
   prints nothing.
4. `grep -n -E '^[0-9]\. ' smith-standards/SKILL.md` prints four lines
   numbered 1 to 4; `git grep -n 'Shorthand you introduced' -- smith-standards/SKILL.md`
   prints nothing.
5. `git grep -c -E '^- (Leave the field|Expand whatever|Let identifiers|Name any referenced|Expand a standing|State that an abbreviation|Before an output is shown|Add a glossary)' -- smith-standards/SKILL.md`
   prints `smith-standards/SKILL.md:8`.
6. `git grep -n 'replace internal index codes' -- smith-ctx-claude` prints
   nothing; `git grep -c -F 'a term the field or the team' -- smith-ctx-claude/scripts/coined-shorthand-lint.mjs`
   prints `smith-ctx-claude/scripts/coined-shorthand-lint.mjs:1`;
   `sh tests/smith-ctx-claude/scripts/coined-shorthand-lint.sh`
   exits 0.
7. `git grep -n 'descriptive names' -- smith-ctx-claude/references/HOOKS.md`
   prints nothing.
8. `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0 and
   `GITHUB_REPOSITORY=tianjianjiang/smith sh smith-preflight/scripts/anchor-signatures.sh`
   prints `anchor-signatures PASS`.

### Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-08: the decided comment rule and its asset

### Files that change

- `smith-standards/SKILL.md`: the two comment lines become the decided
  text; the naming line under "File Format" is erased.
- `smith-standards/scripts/inline-comment-lint.mjs`: the reminder.
- `smith-standards/scripts/inline-comment-lint.ast-grep.yml`: new, optional.
- `smith-standards/references/HOOKS.md`: the note on the rule file.
- `tests/smith-standards/scripts/inline-comment-lint.ast-grep.sh`: new.
- `docs/smith-standards/`: these documents, the older sections marked
  where this one supersedes them, and four ADRs in `adr/`.

### Order of work

1. `docs(smith-standards): add intent, spec, plan and ADRs for comment rule`.
2. `docs(smith-standards): decide the inline-comment rule, erase the naming line`.
3. `fix(smith-standards): match the comment reminder to the decided rule`.
4. `feat(smith-standards): add an optional ast-grep rule for comments`: the
   test, seen failing without the rule file, then the rule file and its note.

### Risks

- `smith-standards` is always loaded; the change moves its size from 1078
  to 1094 tokens (cl100k_base), measured with
  `uv run --with tiktoken`.
- The test needs ast-grep or npx; it fails when neither is available.
- No test pins the wording of the skill; the Proof commands are run by hand.

### Proof

Run in the repository root.

1. `git grep -c -F -e 'Each finished block of generated code, saved to a file or not, is checked for comments.' -e 'A flagged block is regenerated without the comment, with the information it carried moved into names or extracted functions.' -e 'When the block is still flagged after 2 regenerations, the reply shows the flagged comment and asks the user what to do with its information.' -e 'Add no inline comments to code' -e 'Allowed exceptions (not inline comments)' -- smith-standards/SKILL.md`
   prints `smith-standards/SKILL.md:3`, the three decided sentences sharing one line;
   `git grep -n -e 'Code that would need an inline comment' -e 'When neither works' -- smith-standards/SKILL.md`
   prints nothing.
2. `git grep -n 'Names follow the naming conventions' -- smith-standards/SKILL.md`
   prints nothing.
3. `git grep -n 'Code must be self-documenting' -- smith-standards/SKILL.md`
   prints nothing.
4. `git grep -n -e 'Code that would need an inline comment' -e 'When neither works' -- smith-standards/scripts/inline-comment-lint.mjs`
   prints nothing;
   `git grep -c -F 'still flagged after 2 regenerations' -- smith-standards/scripts/inline-comment-lint.mjs`
   prints `smith-standards/scripts/inline-comment-lint.mjs:1`;
   `sh tests/smith-standards/scripts/inline-comment-lint.sh` prints
   `PASS: inline-comment-lint`.
5. `git grep -n -i 'ast-grep' -- smith-standards/SKILL.md` prints nothing;
   `git grep -n -e 'ast-grep 0.51.0' -e 'JavaScript, Python, Bash and YAML' -e 'Optional: no hook' -- smith-standards/references/HOOKS.md`
   prints three lines.
6. `sh tests/smith-standards/scripts/inline-comment-lint.ast-grep.sh` prints
   `PASS: inline-comment-lint.ast-grep`.
7. `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0 and
   `GITHUB_REPOSITORY=tianjianjiang/smith sh smith-preflight/scripts/anchor-signatures.sh`
   prints `anchor-signatures PASS`.
8. `sh tools/test/run.sh --all` prints `ALL PASS`, apart from the failing
   Tests 23 to 31 of `smith-ctx-claude/scripts/test-inject-plan.sh` that
   `origin/main` already has.

### Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-10: the comment-rule citation in HOOKS.md names a section

### Files that change

- `smith-standards/references/HOOKS.md`: the citation in the
  `inline-comment-lint` entry.
- `docs/smith-standards/`: these documents. No ADR: the pointer form is
  decided in `docs/smith-axiom-identifier/adr/`.

### Order of work

1. `docs: add intent, spec and plan for the comment citation`.
2. `fix(smith-standards): cite the comment rule by section in HOOKS.md`.

### Risks

- A renamed section breaks the citation as a line range would; the section
  name is a prose label, not a selector the identifier skill defines.

### Proof

- `git grep -n 'SKILL.md:[0-9]' -- smith-standards/references/HOOKS.md`
  prints nothing and exits 1 (§citation-by-section).
- `git grep -c 'Inline Comments' -- smith-standards/references/HOOKS.md`
  prints `smith-standards/references/HOOKS.md:1`.
- `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0.
- `sh tools/test/run.sh --all` prints `ALL PASS`.

### Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-16: the locator-pointer test is erased

The test `locator-pointer` carried out three scenarios of `spec.md`. The
notice line and the anchor hashes (§pointer-notice and §anchors-hold) are
checked for every skill by `smith-axiom-identifier/scripts/verify-anchors.sh`,
whose own test is `tests/smith-axiom-identifier/scripts/verify-anchors.sh`, so
no check is lost there. What only this test checked is that the bullet holds
the pointer (§locator-pointer); that is Proof command 1 below. Its second
half, that the bullet does not restate two phrases of the former locator
rule, guarded the one rewrite that made the bullet a pointer and states no
invariant, so it goes.

### Files that change

- the test `locator-pointer`, in `smith-standards/scripts/tests/`: erased by `git rm` in the
  reviewable diff.
- This folder.

### Risks

- A reworded bullet makes command 1 print `0` until the command follows it.

### Proof

Run in the repository root.

1. `awk '/^- Name any referenced work in full on first use/ { on = 1; print; next } on && /^- / { exit } on { print }' smith-standards/SKILL.md | grep -c -F 'axiom-identifier/SKILL.md#locator-v'`
   prints `1`.
2. `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0 and prints
   `0 problems`; it reports a missing or misplaced pointer notice line.

### Definition of done

What the repository requires of every change: the quality gates of
`smith-dev`, a `smith-preflight` GO, and a converged `smith-review` with its
receipt.
