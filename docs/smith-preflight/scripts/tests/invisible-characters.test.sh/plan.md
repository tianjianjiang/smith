# Plan: invisible-character test (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-preflight/scripts/tests/invisible-characters.test.sh`: new test.
- `smith-style/scripts/tests/attribution.test.sh`: line 192 builds U+200B
  at run time from a visible escape.
- `docs/smith-preflight/scripts/tests/invisible-characters.test.sh/`: these
  documents and two ADRs.

## Order of work

1. `docs(smith-preflight): add intent, spec, plan and ADRs for the invisible-character test`.
2. `test(smith-preflight): reject invisible characters in tracked files`,
   carrying the rewrite of line 192; the test fails on the literal before
   the rewrite and passes after it.

## Risks

- A later tracked file with a legitimate invisible character fails the test
  until it is rewritten or an allowlist entry is added.
- `git grep -P` needs PCRE2; the test stops with a `FAIL:` line when git
  rejects the pattern.

## Proof

- Before the rewrite, `sh smith-preflight/scripts/tests/invisible-characters.test.sh`
  prints `FAIL:` naming `smith-style/scripts/tests/attribution.test.sh:192`.
- After it, the same command prints `PASS: invisible-characters: repository`.
- `sh smith-style/scripts/tests/attribution.test.sh` still passes, so the
  zero-width case runs on the escape-built character.
- `git grep -nP '\x{200B}'` prints nothing.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
