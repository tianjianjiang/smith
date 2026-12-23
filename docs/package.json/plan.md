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

## 2026-12-23: the skills ship in the same package

### Files that change

- `package.json`: `pi.skills` is `["smith-*"]`; the other fields stay.
- `tests/package.json.sh`: the checks of `spec.md` §skills-pattern,
  §skills-match, §skills-load-once, §skills-double-listing and §gate-path.
- `README.md`: the pi lines of "Quick start" (the install line replaces the
  `skills` setting), the pi row of the harness table and the pi part of the
  "A skill was not offered" row.
- `docs/package.json/`: these documents, `adr/2026-12-22-skills-in-package.md`
  (supersedes `adr/2026-12-18-package-manifest.md`, whose front matter gets
  `status: superseded` and `superseded-by`) and `adr/2026-12-23-skills-pattern.md`.
- Not edited: `smith-ctx-pi/scripts/skill-load-gate.mjs` and
  `smith-ctx-pi/scripts/lib/skills-loaded.mjs`; the path they see is the same
  (§gate-path).

### Order of work

1. Commit these documents.
2. Extend `tests/package.json.sh`; run it; it fails because `pi.skills` is
   missing.
3. Add `pi.skills` to `package.json` until the test passes.
4. Change the pi lines of `README.md`; run `tests/README.md.sh`.
5. Run the repository's test runner.
6. Ship with `/smith-ship`. After the merge, the person who owns the pi
   settings runs `pi install «checkout»` (or keeps the existing package entry)
   and then drops the `skills` entry that names the checkout; a session then
   runs `/reload`. The settings are not part of this change.

### Risks

- A `skills` entry in the settings that names a different checkout than the
  package: pi keeps the first skill of a name and warns about the other, and
  the settings entry wins. Install first, drop the entry second, and name one
  checkout in both.
- A folder `smith-«name»-local` in the checkout would load; that is wanted, as
  it loads today through the settings entry (`adr/2026-12-23-skills-pattern.md`).
- The git source clones the default branch, so `pi install git:...` carries the
  skills only after the merge; the local path was checked.
- A skill whose `name` differs from its folder name still loads under the
  `name`; the test fails then, so the two stay equal.
- A future pi that changes how a manifest glob or a skill folder is collected:
  the loader check of the test fails after the upgrade.

### Proof

- `sh tests/package.json.sh` prints `PASS: package.json`; before `pi.skills`
  exists it fails.
- With a scratch agent folder, `pi install «checkout»` stores one `packages`
  entry, and pi's loader offers 55 skills of the checkout, each once, beside
  the 20 extensions, with no diagnostic.
- With a scratch copy of the root, holding a link to a skill folder of another
  repository, in `packages` and in `skills`, no skill occurs twice and every
  `smith-*` skill is offered; as a package alone the link is not offered.
- `sh tests/README.md.sh` prints `PASS`.
- `sh tools/test/run.sh --all` prints `ALL PASS`.

### Definition of done

What the repository requires of every change:

- Formatters, linters and tests pass (`smith-dev/SKILL.md`, "Code Quality").
- `/smith-preflight` gives GO (`smith-preflight/SKILL.md`).
- `/smith-review` reports converged and its receipt is recorded
  (`smith-review/SKILL.md`, steps 5 and 6).
- Commit messages, branch name and pull request body follow
  `smith-style/SKILL.md` and `smith-gh-pr/SKILL.md`.
- This plan matches what was built.
