# Intent: update the pinned actions and pi with Dependabot

## Problem

`.github/workflows/ci.yml` runs `actions/checkout@v7.0.1`, pinned to a commit
by `.github/workflows/actions.lock`. A pin never moves, so a new release of
the action, including a security fix, reaches the repository only when a person
notices it and runs `gh actions-lock` by hand. The lock file in `.github/pi/`
pins pi, and that pin does not move by itself either.

## Proposed outcome

When an action the workflow uses has a new release, a pull request appears that
changes the workflow and its lockfile entry together. When pi has a new version,
a pull request appears that updates it in `.github/pi/`
([2026-12-24-pi-install](../workflows/ci.yml/adr/2026-12-24-pi-install.md)).
Each pull request runs the same CI as any other and can be merged under the same
rules.

## Affected users and systems

`.github/workflows/ci.yml`, `.github/workflows/actions.lock`, `.github/pi/`,
`.github/dependabot.yml`, and whoever reviews and merges the pull requests
Dependabot opens.

## Constraints

- The workflow is onboarded to the lockfile. GitHub's page
  https://docs.github.com/en/actions/how-tos/secure-your-work/lock-workflow-dependencies
  states: "When Dependabot opens a version update for an action in a workflow
  you've onboarded, it also regenerates the matching lockfile entry in the same
  pull request." A Dependabot pull request therefore does not fail for a
  lockfile that disagrees with the workflow. The lockfile format is new
  (`version: 'v0.0.3'`), so the first real pull request for an
  action is the proof.
- The actions are pinned by the lockfile, not by a hash in `ci.yml`, which
  holds the tag. GitHub's page
  https://docs.github.com/en/actions/concepts/security/workflow-dependency-lockfiles
  states: "A lockfile also satisfies the separate 'Require actions to be pinned
  to a full-length commit SHA' policy for workflows that are onboarded to it."
  See also `docs/.github/workflows/ci.yml/intent.md`.
- Ruleset 29755650 requires the checks `check` and `action` on `main`. Ruleset
  28612265 requires signed commits (`required_signatures`). Neither has a
  bypass actor. No GitHub document found says that Dependabot's commits are
  signed. Observed: the commits of Dependabot in the public repository
  `actions/runner` read `verified: true`, `reason: valid` through the API
  (5 of 5 sampled). The pull request is squash-merged, so the commit that
  reaches `main` is made and signed by GitHub, as the last commits of `main`
  show.
- `.github/workflows/ci.yml` has no check of commit messages, pull request
  titles or attribution, runs with read-only permissions and uses no secret. A
  Dependabot pull request passes CI with or without a commit prefix. The
  repository's commit rule is Conventional Commits (`smith-style`), so a title
  such as "Bump actions/checkout from 7.0.1 to 7.0.2" would break the
  convention in the squash commit on `main`.
- For the ecosystem `github-actions`, the options reference
  (https://docs.github.com/en/code-security/dependabot/working-with-dependabot/dependabot-options-reference)
  states: "For GitHub Actions, use the value /. Dependabot will search the
  /.github/workflows directory, as well as the action.yml/action.yaml file from
  the root directory."

## Open questions

- Whether Dependabot writes "Bump" or "bump" after the prefix is not stated in
  GitHub's documents. It is unknown until the first pull request. Conventional
  Commits accepts both.

## Out of scope

- The composite action `smith-axiom-identifier/action.yml`. It has one `run`
  step and no `uses`, so it holds no action to update. The documents name no
  rule for an `action.yml` in a subfolder, so a `directories` value for one is
  decided if that file ever gains a `uses`.
- Changing `ci.yml` or `actions.lock`.
- Ecosystems other than `github-actions` and `npm`, and the root `package.json`,
  which declares no dependencies.
- Grouping, the open pull request limit and the cooldown. Dependabot's
  defaults hold: five open pull requests and a cooldown of 3 days.
