# Plan: attribution-guard for pi

> What is asked for, in `intent.md`; what must hold, in `spec.md`.

## Files that change

- `smith-ctx-pi/scripts/attribution-guard.mjs` (new): the extension.
- `tests/smith-ctx-pi/scripts/attribution-guard.sh` (new).
- `smith-ctx-pi/SKILL.md` and `smith-ctx-pi/references/EXTENSIONS.md`: "Git guards".
- `smith-style/scripts/attribution.sh`: the option `--only «source»`, which asks one line of the sources list and refuses a path that is no line; `smith-style/scripts/lib/attribution.mjs`: `expectedAttributionWithEnv` passes it.
- `docs/smith-ctx-pi/scripts/attribution-guard.mjs/`: these documents.

## Order of work

1. Commit these documents.
2. Write the test of `spec.md`; run it; it fails.
3. Write the extension until it passes.
4. Run the repository's test runner.

## Risks

- A pi version that renames the `bash`, `edit` or `write` tool or its input
  keys leaves the calls unmatched; only the check under "Verify" in
  `EXTENSIONS.md` after an upgrade can catch it.
- A guard that fails to load is skipped by pi with a warning; the loader step
  of the test is the guard against that.

## Proof

- `sh tests/smith-ctx-pi/scripts/attribution-guard.sh` prints `PASS: pi attribution-guard; pi loads it`; before the
  extension exists it fails.

## Definition of done

What the repository requires of every change:

- Formatters, linters and tests pass (`smith-dev/SKILL.md`, "Code Quality").
- `/smith-preflight` gives GO (`smith-preflight/SKILL.md`).
- `/smith-review` reports converged and its receipt is recorded
  (`smith-review/SKILL.md`, steps 5 and 6).
- Commit messages, branch name and pull request body follow
  `smith-style/SKILL.md` and `smith-gh-pr/SKILL.md`.
- This plan matches what was built.
