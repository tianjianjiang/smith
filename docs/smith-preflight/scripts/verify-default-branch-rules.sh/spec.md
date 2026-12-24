# smith-preflight default-branch-rules probe — Spec

> The why is in `intent.md`; the order of work is in `plan.md`. The script is
> `smith-preflight/scripts/verify-default-branch-rules.sh`, the test is
> `tests/smith-preflight/scripts/verify-default-branch-rules.sh`. The probe
> reads `GET repos/{owner}/{repo}` and
> `GET repos/{owner}/{repo}/rules/branches/{branch}` and, when needed,
> `GET repos/{owner}/{repo}/contents/.github/workflows?ref={branch}` through
> `gh api`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.
The required rule names are `deletion`, `non_fast_forward`, `pull_request`
and `required_signatures`, and `required_status_checks` while the default
branch holds a CI workflow: a `.yml` or `.yaml` file directly under
`.github/workflows/` on that branch. The recommended values
are `required_status_checks.strict_required_status_checks_policy` true,
`pull_request.required_review_thread_resolution` true,
`pull_request.allowed_merge_methods` ["squash"] and
`pull_request.required_approving_review_count` 0. Every verdict line starts
`default-branch-rules`.

## §probe-in-skill

**EARS**: The Default branch rules probe line of `smith-preflight/SKILL.md`
shall run `smith-preflight/scripts/verify-default-branch-rules.sh`, the tool
grant of `SKILL.md` shall allow it, and `SKILL.md` shall hold a Checks entry
and a paragraph named `default-branch-rules`.

**GWT**:
- Given `smith-preflight/SKILL.md`
- When the test extracts the one live-state line that runs the probe, the
  `allowed-tools` line, the Checks list and the paragraphs
- Then the line runs with `CLAUDE_CONFIG_DIR` set and unset, the grant
  covers it, and the entry and the paragraph exist

## §verdict-pass

**EARS**: While every required rule name applies to the default branch, the
probe shall print `default-branch-rules PASS — rules apply to «branch»:
«names»` and exit 0. Each name is listed once, in the order of its first
appearance, even when several rulesets hold it.

**GWT**:
- Given a stub `gh` that answers with the five rules of a protected branch,
  one whose answer holds more than five rules, and one whose answer holds
  `deletion` and `non_fast_forward` twice
- When the probe runs
- Then each prints that line with every name once, in the order the answer
  gave them, and exits 0

## §verdict-missing

**EARS**: While a required rule name does not apply, the probe shall print
`default-branch-rules FAIL:missing-rules(«names»)` with the missing names
comma-separated and exit 1; when no rule applies and the default branch
holds a workflow, all five names are missing.

**GWT**:
- Given a stub `gh` whose answer lacks `required_status_checks` and whose
  default branch holds a workflow, and another whose answer is empty
- When the probe runs
- Then the first prints `FAIL:missing-rules(required_status_checks)` and the
  second names all five; both exit 1

## §no-ci

**EARS**: While `required_status_checks` does not apply and the default
branch holds no workflow, the probe shall not count that name as missing and
shall append `; note: no CI, so no required_status_checks` after the other
notes; a missing name among the other four still fails.

**GWT**:
- Given a stub `gh` whose rules lack `required_status_checks` and whose
  `.github/workflows` listing is a 404, or holds only `README.md`
- When the probe runs
- Then the line is `PASS — rules apply to «branch»: «names»; note: no CI, so no required_status_checks` and exits 0
- And with `deletion` also missing it prints `FAIL:missing-rules(deletion)`

## §ci-lookup

**EARS**: The probe shall list `.github/workflows` of the default branch only
when `required_status_checks` does not apply, through `gh api` with a GET;
a 404 means no workflow, and any other failure of that call prints
`FAIL:«last line it printed»`.

**GWT**:
- Given a stub `gh` that logs its arguments, with the rule present, absent
  with a workflow listing, and absent with a network failure on the listing
- When the probe runs
- Then the log holds two calls in the first case and three in the others,
  and the last case prints a `FAIL:` line and exits 1

## §note-differs

**EARS**: While a recommended parameter of an applying rule differs from its
recommended value, the probe shall append `; note: «rule».«parameter» is
«value», recommended «value»` to the `PASS` line, one note per differing
value, and still exit 0. Every rule of a type is compared, and a value that
appears in two rules gives one note.

**GWT**:
- Given a stub `gh` whose `pull_request` rule allows `["merge","squash"]`
- When the probe runs
- Then the line is `PASS` and ends with `; note: pull_request.allowed_merge_methods is ["merge","squash"], recommended ["squash"]`
- And when a second `pull_request` rule allows `["merge","squash","rebase"]`
  the line ends with that value's note too, and the same value in two rules
  gives one note

## §note-absent

**EARS**: While a recommended parameter is missing from an applying rule, the
probe shall print its note with `is absent`, once however many rules of the
type lack it.

**GWT**:
- Given a stub `gh` whose `pull_request` rule has no
  `required_approving_review_count`
- When the probe runs
- Then the line ends with `; note: pull_request.required_approving_review_count is absent, recommended 0`
- And a second `pull_request` rule that lacks a parameter the first has gives
  that parameter's note too, once when a third rule lacks it as well

## §no-github-remote

**EARS**: While `gh` reports that the folder is not a git checkout, has no
remote, or has no remote on GitHub, the probe shall print
`default-branch-rules N/A:no-github-remote` and exit 0. Any other failure to
name the repository, such as an unreadable git configuration, is a `FAIL`
under §cannot-ask.

**GWT**:
- Given a stub `gh` that fails with "no git remotes found", with "none of
  the git remotes configured", or with "not a git repository"
- When the probe runs
- Then each prints that line and exits 0
- And a stub that fails with a permission error on `.git/config` prints
  `FAIL:«its last line»` and exits 1

## §cannot-ask

**EARS**: While `gh` is absent, the probe shall print
`default-branch-rules FAIL:no-gh`; while `gh` exits 4 it shall print
`FAIL:not-logged-in`; while `gh` fails otherwise it shall print
`FAIL:«last line it printed»`; while the answer is not in the
expected form it shall print `FAIL:unreadable-output`; each exits 1.

**GWT**:
- Given no `gh` on `PATH`, a stub that fails because `git` is absent (its
  text, such as "unable to find git executable", is printed), a stub that
  exits 4, stubs that fail with a network text and with an HTTP 401 text,
  and a stub that prints unexpected text
- When the probe runs
- Then each prints its line and exits 1

## §read-only

**EARS**: The probe shall call only `gh api` with a GET of the repository,
of its branch rules and, under §ci-lookup, of its workflow folder.

**GWT**:
- Given a stub `gh` that logs its arguments
- When the probe runs
- Then every call is `api repos/{owner}/{repo}...` with no method flag and
  no `--input` or `--field`

## §api-version

**EARS**: The probe shall send `X-GitHub-Api-Version: 2026-03-10` with every
`gh api` call.

**GWT**:
- Given a stub `gh` that logs its arguments
- When the probe runs and makes its three calls
- Then every logged call holds `-H X-GitHub-Api-Version: 2026-03-10`

## §checkout-only

**EARS**: The probe shall make every `gh` call without `GH_REPO` and
`GH_HOST`, so that the repository it reports is the one of the checkout.

**GWT**:
- Given `GH_REPO` and `GH_HOST` set to another repository and host, and a
  stub `gh` that logs the two variables it sees
- When the probe runs
- Then every call saw both unset

## §branch-names

**EARS**: The probe shall read the default branch of any name git allows,
percent-encoding every byte of the name except letters, digits, `-`, `.`,
`_`, `~` and `/` in the rules path and the workflow query, and shall print
`FAIL:unreadable-output` for a name with a space, a control character or one
of `~^:?*[\`.

**GWT**:
- Given a stub `gh` whose default branch is `release+stable`, then
  `release/v2`, then `a~b`
- When the probe runs
- Then the first call logs `release%2Bstable` in the path and in `ref=`, the
  second logs the slash unchanged, and the third prints
  `FAIL:unreadable-output`
