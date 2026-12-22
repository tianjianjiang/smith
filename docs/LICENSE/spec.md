# Spec: an open-source license for the repository

> The why is in `intent.md`; the decision is in `adr/`. The file is `LICENSE`
> at the repository root. The template is GitHub's MIT license template
> (`gh api licenses/mit --jq .body`). The test is `tests/LICENSE.sh`.

## §file-exists

**EARS**: The repository shall hold a regular file `LICENSE` at its root.

**GWT**:
- Given a checkout of the repository
- When the path `LICENSE` is looked up at the root
- Then it is a regular file.

## §matches-template

**EARS**: The `LICENSE` file shall equal GitHub's MIT license template with
`[year]` and `[fullname]` replaced and no other difference.

**GWT**:
- Given the template from `gh api licenses/mit --jq .body` and the `LICENSE`
  file
- When the copyright line of each is set aside and the remaining lines are
  compared
- Then they are identical, and the set-aside line of the template is
  `Copyright (c) [year] [fullname]`.

## §placeholders-filled

**EARS**: The `LICENSE` file shall hold one copyright line made of a
four-digit year and a non-empty holder, and no placeholder in square brackets.

**GWT**:
- Given the `LICENSE` file
- When its lines are searched for `[year]`, `[fullname]` and for the copyright
  line pattern `Copyright (c) «year» «holder»`
- Then no placeholder is found and exactly one copyright line matches.

## §detected-as-mit

**EARS**: When the change is merged, GitHub shall report the license of the
repository as MIT.

**GWT**:
- Given the merge of the change into the default branch
- When `gh repo view --json licenseInfo` is run for the repository
- Then `licenseInfo.key` is `mit`. This is checked by hand after the merge, as
  `plan.md` ("Proof") says; no test can run before the merge.
