# Spec: Dependabot version updates

Authoritative code: `.github/dependabot.yml`. The scenarios are carried out
with the commands under "Proof" in `plan.md`.

## §config-covers-workflows

The file `.github/dependabot.yml` shall use configuration version 2, with a
first update block for the ecosystem `github-actions` with the directory `/`
and a second for the ecosystem `npm` with the directory `/.github/pi`
([2026-12-24-pi-install](../workflows/ci.yml/adr/2026-12-24-pi-install.md)).
Both are weekly and use the prefix `build`.

- Given the file `.github/dependabot.yml` of the commit under test
- When the command for the `github-actions` block of `plan.md` "Proof" 1 runs
- Then it prints `[2, "github-actions", "/", "weekly", "build"]`, and its first
  three values are 2, `github-actions` and `/`.
- Given the file `.github/dependabot.yml` of the commit under test
- When the command for the `npm` block of `plan.md` "Proof" 1 runs
- Then it prints `["npm", "/.github/pi", "weekly", "build"]`.

## §weekly-schedule

While the file is in place, Dependabot shall look for new versions of the
actions once a week
([2026-12-17-update-schedule](adr/2026-12-17-update-schedule.md)).

- Given the file `.github/dependabot.yml` of the commit under test
- When the command for the `github-actions` block of `plan.md` "Proof" 1 runs
- Then its fourth value is `weekly`.

## §conventional-title

When Dependabot opens a pull request, its commit message and title shall start
with `build:`
([2026-12-23-build-commit-prefix](adr/2026-12-23-build-commit-prefix.md)).

- Given the file `.github/dependabot.yml` of the commit under test
- When the command for the `github-actions` block of `plan.md` "Proof" 1 runs
- Then its fifth value is `build`.
- Given the merge of the file to `main`
- When the check of `plan.md` "Proof" 2 reads Dependabot's first pull request
- Then the title starts with `build: `.

## §lockfile-follows-workflow

When Dependabot raises an action in `.github/workflows/ci.yml`, the pull
request shall change `.github/workflows/actions.lock` in the same commit.

- Given the merge of the file to `main` and a newer release of an action the
  workflow uses
- When the check of `plan.md` "Proof" 2 lists the files of Dependabot's first
  pull request that raises an action
- Then it lists both `.github/workflows/ci.yml` and
  `.github/workflows/actions.lock`.

## §pull-request-passes-rules

Where a Dependabot pull request exists, the checks `check` and `action` shall
run on it and the squash commit that reaches `main` shall be signed.

- Given Dependabot's first pull request
- When the check of `plan.md` "Proof" 2 reads its checks and, after the
  merge, the verification of the squash commit
- Then `check` and `action` succeed and the commit reads `verified: true`.
