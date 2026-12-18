# Spec: automatic registration of the pi extensions

> The why is in `intent.md`; the decisions are in `adr/`. The registration is
> the `pi` key of `package.json`. The tests are in `tests/package.json.sh`,
> which sources `tools/test/helpers/pi-loader.sh`. The form of a pi package
> and its manifest is pi's
> (https://github.com/earendil-works/pi/blob/v1.10.0/packages/coding-agent/docs/packages.md).

## §one-pattern

**EARS**: The `pi.extensions` field of `package.json` shall hold exactly one
entry, the pattern `smith-ctx-pi/scripts/*.mjs`.

**GWT**:
- Given `package.json`
- When `pi.extensions` is read
- Then it is the list with the single entry `smith-ctx-pi/scripts/*.mjs`.

## §minimal

**EARS**: `package.json` shall hold no top-level field other than `name`,
`private` and `pi`.

**GWT**:
- Given `package.json`
- When its top-level keys are listed
- Then they are `name`, `private` and `pi`, and no `dependencies`, `scripts`
  or `type`.

## §matches-extensions

**EARS**: The pattern shall match every `.mjs` file directly in
`smith-ctx-pi/scripts/` and no other file.

**GWT**:
- Given the pattern and the folder `smith-ctx-pi/scripts/`
- When the pattern is expanded from the repository root
- Then the result equals the `.mjs` files in that folder, and the folder `lib/`
  and its files are not in it.

## §retired-file

**EARS**: When a file leaves `smith-ctx-pi/scripts/`, the expansion of the
pattern shall no longer hold it, and no other file shall need an edit.

**GWT**:
- Given a scratch copy of the folder with one `.mjs` file moved away
- When the pattern is expanded in the copy
- Then the moved file is absent and the others are present.

## §loads-once

**EARS**: Where `pi` is on `PATH`, pi's own loader, given a scratch agent folder
and the repository as a local package, shall load each matched file once and
report no error.

**GWT**:
- Given a scratch agent folder whose settings name the repository root as a
  package
- When pi's resource loader loads the extensions
- Then the number of extensions equals the number of matched files, each path
  occurs once and the error list is empty; without `pi` the check is skipped
  and says so.

## §independent

**EARS**: `package.json` shall name no Claude Code folder, file or variable.

**GWT**:
- Given `package.json`
- When searched for `.claude`, `CLAUDE` and `hooks.json`
- Then nothing is found.
