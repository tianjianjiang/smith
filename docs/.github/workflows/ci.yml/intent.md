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
