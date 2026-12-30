# Plan: a skill for credentials and personal data during agent work (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-secrets/SKILL.md`: new; the three rules.
- `smith-secrets/references/COMPRESSED-STORES.md`: new; the LevelDB and
  Snappy example.
- `evals/smith-secrets/SKILL.md/skill-trigger.json`: new;
  `eval.yaml` and `cases/count-only-scan.yaml`: one behaviour case, written
  and not run, as `smith-skills/SKILL.md` asks of a change to a skill body.
- `README.md`: one row in the stage table "Session and memory".
- `docs/smith-secrets/`: these documents.

`AGENTS.md`, `smith-guidance`, `smith-standards`, `smith-removal`,
`smith-ctx-claude` and `smith-ctx-pi` do not change.

## Order of work

1. Documents, one commit.
2. Trigger eval and behaviour case, before the skill text.
3. `smith-secrets/SKILL.md` and its reference, then the `README.md` row.
4. The owner reads every word of the two skill files before they are final.

## Risks

- The description does not trigger when a task touches a credential, and
  does trigger on a task for `smith-secret-guard-local`: the trigger eval
  carries both cases.
- The skill restates a rule of another skill, and the two drift: Proof 5.
- A literal marker or credential-shaped text enters a committed file: Proof 7.
- The LevelDB or Snappy facts change in a later release: each fact cites a
  commit-pinned URL, so it stays true for that commit.

## Proof

Run in the repository root.

1. `git grep -c -e 'Never print' -e 'never print' -- smith-secrets/SKILL.md`
   prints a count of at least 1, and
   `git grep -c -i -e 'commit message' -e 'memory' -e checkpoint -- smith-secrets/SKILL.md`
   prints a count of at least 1 (SEC-1, SEC-2), and
   `git grep -c 'public signature' -- smith-secrets/SKILL.md` prints a count
   of at least 1 (SEC-2).
2. `git grep -c -e '--count-matches' -- smith-secrets/SKILL.md`
   prints a count of at least 1 (SEC-3).
3. `git grep -c -i -e 'filter' -e 'whole line' -- smith-secrets/SKILL.md`
   prints a count of at least 1 (SEC-4).
4. `git grep -c 'references/COMPRESSED-STORES.md' -- smith-secrets/SKILL.md`
   prints 1 or more;
   `git grep -c -i 'example' -- smith-secrets/references/COMPRESSED-STORES.md`
   prints 1 or more; and
   `git grep -o -h -E 'github.com/(google/leveldb|google/snappy)/blob/[0-9a-f]+' -- smith-secrets/references/COMPRESSED-STORES.md | sort -u`
   prints only lines that hold 40 hex digits (SEC-5).
5. `git grep -n -i -e claude -e 'pi ' -e orca -e protectedIdentifiers -e 'Safety Rules' -e Trash -- smith-secrets`
   prints nothing (SEC-6).
6. `sed -n 1,4p smith-secrets/SKILL.md` shows `name: smith-secrets` and a
   description with "Use when"; `git grep -c smith-secrets -- AGENTS.md`
   prints nothing (SEC-7).
7. `git grep -c smith-secrets -- README.md` prints 1, and
   `git grep -l -e should_trigger -e should_not_trigger -- evals/smith-secrets`
   prints the eval file (SEC-8).
8. Over the working tree and `origin/main..HEAD`, the secret scan of
   `smith-preflight` finds nothing; and a count-only search of
   `smith-secrets`, `docs/smith-secrets` and `evals/smith-secrets` for the
   marker classes the skill names (a key block header, a vendor token
   prefix, an assignment to a credential variable) prints no file with a
   count above 0 (SEC-9).
9. `sh tools/test/run.sh` passes, and `sh tools/test/run.sh --all` passes
   before the push; the last lines and the time go into the pull request.
10. `GITHUB_REPOSITORY=tianjianjiang/smith sh smith-axiom-identifier/scripts/verify-anchors.sh`
    prints no problem.

## Definition of done

Checked for every change of this repository: the quality gates of
`smith-dev`, a `smith-preflight` GO, and a converged `smith-review` with its
receipt (`smith-review/SKILL.md`).
