# Intent: pin the actions of the CI workflow

## Problem

`.github/workflows/ci.yml` names its checkout action by a tag,
`actions/checkout@v7.0.1`. A tag can be moved, so a hijacked tag would run
unreviewed code in CI. The repository requires that CI actions be pinned to
hashes.

## Proposed outcome

Every action the workflow runs resolves to one immutable commit that a
reviewer can see in a diff, and a change of that commit fails the check
before the action runs.

## Affected users and systems

`.github/workflows/ci.yml`, `.github/workflows/actions.lock`, and everyone
whose pull request runs CI.

## Constraints

The workflow dependency lockfile `.github/workflows/actions.lock`, written by
`gh actions-lock`, is the repository's pin since #416. It records
`actions/checkout@v7.0.1` as commit
`3d3c42e5aac5ba805825da76410c181273ba90b1`, which is the commit the tag
`v7.0.1` points at (`gh api repos/actions/checkout/git/ref/tags/v7.0.1`
returns that commit directly, not a tag object). `gh actions-lock --no-fix`
reports the workflow valid. GitHub's page on workflow dependency lockfiles
(https://docs.github.com/en/actions/concepts/security/workflow-dependency-lockfiles)
states that the locked commit is what runs when the workflow executes, and
that pinning a hash in the workflow file is then no longer necessary. The
repository also requires pinned actions (`sha_pinning_required` in its
actions permissions).

## Open questions

None.

## Out of scope

- Changing `ci.yml`. The premise that the action is unpinned is false: the
  lockfile pins it to the full commit hash, and the workflow has no other
  `uses:`. Writing the hash in the file would invalidate the lockfile
  (`gh actions-lock --no-fix` rejects that form).

## 2026-12-22: check the lockfile in CI

### Problem

`.github/workflows/actions.lock` is the repository's pin for the actions CI
runs, and it is written by a tool on a maintainer's machine. Nothing in CI
checks it. A pull request can change a `uses:` line without the lockfile, or
change the lockfile to a commit that is not the action's, and CI stays green
until the runner rejects the workflow at job start.

### Proposed outcome

Every pull request and every push to `main` fails CI when the lockfile does
not cover the workflows or a locked commit no longer verifies upstream. The
check changes nothing in the repository and needs no more access than the
tests already have. The same method can be copied to other repositories.

### Affected users and systems

`.github/workflows/ci.yml` (job `check`), `.github/workflows/actions.lock`,
everyone whose pull request runs CI, and the weekly Dependabot pull requests of
`.github/dependabot.yml`.

### Constraints

The default branch requires the jobs `check` and `action`
([2026-12-17-required-checks](adr/2026-12-17-required-checks.md)). The check
adds a third-party action, so that action is itself pinned in the lockfile. The
Dependabot pull requests that bump an action must keep passing.

### Open questions

None.

### Out of scope

- A workflow that pushes a relocked lockfile to a pull request branch. GitHub's
  documentation says Dependabot regenerates the lockfile entry in its own pull
  request, so no such push is needed
  ([2026-12-22-dependabot-relock](adr/2026-12-22-dependabot-relock.md)).
- Pinning actions in the workflow file by hash. The lockfile is the pin.

## 2026-12-24: pi for the loader checks

### Problem

The runner had no pi, so CI skipped the loader checks
([2026-12-24-pi-install](adr/2026-12-24-pi-install.md)). An extension that fails
to load stops every normal start of pi.

### Proposed outcome

The job `check` loads each pi extension with the loader of a locked version of
pi, and fails when pi is missing.

### Affected users and systems

`.github/workflows/ci.yml` (job `check`), `.github/pi/`,
`.github/dependabot.yml`, `tools/test/helpers/pi-loader.sh`, and everyone whose
pull request runs CI.

### Constraints

The install runs no dependency lifecycle script
([2026-12-24-pi-install](adr/2026-12-24-pi-install.md)).

### Open questions

None.

### Out of scope

- How a person installs pi on their own machine.

## 2026-12-24: the anchor checks apart from pi

### Problem

With pi installed in the job `check`, the anchor checks of that job would run
after the tests, which load pi from npm, so that code could change what the
checks ran or read.

### Proposed outcome

The anchor checks that are steps of `ci.yml` run in a job that installs no npm
package, and on a pull request a failed one still blocks the merge.

### Affected users and systems

The jobs `anchors`, `check` and `action` of `.github/workflows/ci.yml`.

### Constraints

The ruleset that requires the jobs `check` and `action`
([2026-12-17-required-checks](adr/2026-12-17-required-checks.md)) and these job
names stay as they are.

### Open questions

None.

### Out of scope

- The check of this repository that the job `action` already runs, and the one
  that the test suite runs in the job `check`.
