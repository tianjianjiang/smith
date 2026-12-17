# Spec: the verify-anchors action

Authoritative code: `smith-axiom-identifier/action.yml` and
`smith-axiom-identifier/scripts/verify-anchors.sh`. Fixture helper:
`tools/test/helpers/anchor-fixture.sh`, tested by
`tests/tools/test/helpers/anchor-fixture.sh`. Tests of the action: the `action`
job of `.github/workflows/ci.yml`. Exit statuses and messages of the check are
those of the script's `--help` text and are not restated here.

## §valid-passes

While every anchor of the checked repository matches its section, the action
shall succeed.

- Given a git checkout made by `anchor-fixture.sh «folder» valid`
- When the action runs with `root` set to that folder
- Then the step succeeds.

## §stale-fails

If an anchor of the checked repository does not match its section, the action
shall fail.

- Given a git checkout made by `anchor-fixture.sh «folder» stale`
- When the action runs with `root` set to that folder
- Then the step fails.

## §anchors-only

The action shall check anchors and pointers only and shall not check commit
signatures.

- Given a valid fixture whose only commit is unsigned
- When the action runs with `root` set to that folder
- Then the step succeeds.

## §root-named

Where the caller sets `root`, the action shall check the git checkout that
contains that folder.

- Given a valid fixture and a stale fixture, both outside the workspace
- When the action runs once for each, with `root` set to the fixture
- Then the first run succeeds and the second fails, so each run checked the
  fixture it was given and not the workspace.

## §root-default

Where the caller sets no `root`, the action shall check the checkout around the
working directory.

- Given the workspace of this repository, whose anchors match their sections
- When the action runs with no input
- Then the step succeeds.

## §root-not-an-option

If `root` begins with `-`, the action shall fail with exit status 2, print a
line starting `verify-anchors action:` and run no check.

- Given the input `root` set to `--signatures`
- When the action runs
- Then the step fails. The line printed is `verify-anchors action: root must be
  a folder path, not an option: --signatures`; the same holds for `--help`,
  which the script would otherwise answer with its usage text and exit 0
  without checking.

## §fixture-valid

When `anchor-fixture.sh «folder» valid` runs, it shall make `«folder»` a clean
git checkout that holds one smith-axiom skill and one anchor, which
`verify-anchors.sh` accepts.

- Given a folder that does not exist
- When `anchor-fixture.sh «folder» valid` runs
- Then it exits 0, `verify-anchors.sh «folder»` exits 0 and reports one anchor
  and no problem, and `git status --porcelain` in the folder prints nothing.

## §fixture-stale

When `anchor-fixture.sh «folder» stale` runs, it shall make `«folder»` a git
checkout whose anchor does not match its section.

- Given a folder that does not exist
- When `anchor-fixture.sh «folder» stale` runs
- Then it exits 0 and `verify-anchors.sh «folder»` exits 1 with a line holding
  `does not match its section`.

## §fixture-usage

If `anchor-fixture.sh` gets other than a folder and the kind `valid` or
`stale`, it shall print a line starting `usage:`, exit 2 and make no folder.

- Given no argument, or the kind `odd`
- When `anchor-fixture.sh` runs
- Then it exits 2, prints a line starting `usage:`, and creates no folder.
