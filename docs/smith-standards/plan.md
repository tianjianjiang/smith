# Plan: smith-standards locator pointer (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-standards/SKILL.md`: the notice line and the locator bullet.
- `smith-standards/scripts/tests/locator-pointer.test.sh`: new, and listed
  in `smith-standards/scripts/tests/run-all.sh`.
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

- `sh smith-standards/scripts/tests/locator-pointer.test.sh` fails before
  the change, naming each unmet requirement, and prints
  `PASS: locator-pointer` after it.
- `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0.
- `sh smith-standards/scripts/tests/run-all.sh` prints `ALL PASS`.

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
   `sh smith-standards/scripts/tests/inline-comment-lint.test.sh` exits 0.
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

- No assertion of `smith-ctx-claude/scripts/tests/coined-shorthand-lint.test.sh`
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
   `sh smith-ctx-claude/scripts/tests/coined-shorthand-lint.test.sh`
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
