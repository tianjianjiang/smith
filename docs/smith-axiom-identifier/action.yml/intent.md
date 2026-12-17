# Intent: other repositories check smith anchors with one pinned step

## Problem

A repository that keeps smith-axiom skills or documents with anchors can check
them only by copying the check script into itself, or by cloning smith and
calling the script by path. A copy drifts from smith's script, and a clone
names no version. Neither gives the repository a way to say which version of
the check it runs and to have that version recorded in its action lockfile.

## Proposed outcome

A repository adds one step to its workflow. The step checks the anchors of that
repository's own checkout the way smith checks its own, and fails when an
anchor is stale. smith's own CI shows, on every change, that the step passes a
valid anchor and fails a stale one.

## Success criteria

- A workflow step of another repository, with no input, passes when every
  anchor of its checkout matches its section.
- The same step fails when an anchor of the checkout does not match its section.
- The step checks the folder the caller names when the caller names one, and
  the checkout around the working directory when it names none.
- The step checks anchors only; it does not check signatures, which stay smith's
  own check.

## Affected users and systems

- Maintainers of repositories that use smith-axiom anchors.
- smith's own CI, which tests the step.

## Constraints

- The step runs the script `smith-axiom-identifier/scripts/verify-anchors.sh`
  of the same smith version as the step, not a copy.
- It adds no third-party action, so `.github/workflows/actions.lock` gains no
  entry.
- smith's repository requires actions to be pinned to a full commit hash
  (`sha_pinning_required`) and records pins in `.github/workflows/actions.lock`
  (see `docs/.github/workflows/ci.yml/intent.md`).

## Open questions

None.

## Out of scope

- Cutting a tag or a release, and applying a repository setting. The rules for
  both are decision records (`adr/`); each is carried out apart from this
  change, after it is merged.
- Signature checks (`--signatures`).
- A Claude Code plugin that packages smith skills or hooks.
