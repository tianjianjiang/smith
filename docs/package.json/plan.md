# Plan: automatic registration of the pi extensions

> What is asked for, in `intent.md`; what must hold, in `spec.md`; the
> decisions, in `adr/`.

## Files that change

- `package.json` (new): `name`, `private` and the `pi.extensions` pattern.
- `tests/package.json.sh` (new).
- `tools/test/helpers/pi-loader.sh`: the lookup of pi's package moves into a
  function that `pi_loads` and the new test both call; its test
  `tests/tools/test/helpers/pi-loader.sh` keeps passing.
- `smith-ctx-pi/references/EXTENSIONS.md` ("Install" of each extension) and
  `smith-ctx-pi/SKILL.md` ("Before You Finish"): the install is the package.
- `docs/package.json/`: these documents.

## Order of work

1. Commit these documents.
2. Write `tests/package.json.sh`; run it; it fails because `package.json` does
   not exist.
3. Add `package.json` until the test passes.
4. Change the texts listed above.
5. Run the repository's test runner.
6. Ship with `/smith-ship`.

## Risks

- A pi version that no longer expands a pattern in a package manifest: the
  loader check of the test fails after the upgrade.
- A path left in the user's settings beside the package: pi loaded each file
  once in a scratch check, so it does no harm; the one-time step removes the
  entries so that a retired file does not stay named.
- pi stores the path of a local package relative to its settings folder; a
  moved checkout needs the install again.
- A file in `smith-ctx-pi/scripts/` that is not an extension would be loaded;
  the folder holds extensions only, and `lib/` is a folder the pattern does not
  match.

## Proof

- `sh tests/package.json.sh` prints `PASS: package.json`; before the file exists
  it fails.
- With a scratch agent folder, `pi install «checkout»` stores one `packages`
  entry, and pi's loader reports 20 extensions, each once, with no error.
- `sh tests/tools/test/helpers/pi-loader.sh` prints `PASS: pi-loader`.
- `sh tools/test/run.sh --all` prints `ALL PASS`.

## Definition of done

What the repository requires of every change:

- Formatters, linters and tests pass (`smith-dev/SKILL.md`, "Code Quality").
- `/smith-preflight` gives GO (`smith-preflight/SKILL.md`).
- `/smith-review` reports converged and its receipt is recorded
  (`smith-review/SKILL.md`, steps 5 and 6).
- Commit messages, branch name and pull request body follow
  `smith-style/SKILL.md` and `smith-gh-pr/SKILL.md`.
- This plan matches what was built.
