# Plan: external-write-guard for pi

> What is asked for, in `intent.md`; what must hold, in `spec.md`; the
> decision, in `adr/`.

## Files that change

- `smith-ctx-pi/scripts/external-write-guard.mjs` (new): the extension.
- `smith-ctx-pi/SKILL.md` (new) and `smith-ctx-pi/references/EXTENSIONS.md`
  (new): the member skill and the install and limits.
- `tests/smith-ctx-pi/scripts/external-write-guard.sh` (new).
- `docs/smith-ctx-pi/scripts/external-write-guard.mjs/`: these documents.

## Order of work

1. Commit these documents.
2. Write the test of `spec.md`; run it; it fails.
3. Write the extension until the test passes.
4. Write the skill and the reference.
5. Run the repository's test runner.
6. Ship with `/smith-ship`, as the second layer of the stack whose first
   layer is the neutral core.

## Risks

- A pi version that changes `ctx.ui.confirm` or makes it throw: the handler
  blocks the write. A pi version that renames the `bash` tool or its `command`
  input, or the `tool_call` event itself: the call is not matched and runs
  without a dialog. The test uses a fake pi built from the documented event,
  so it cannot catch that; only the check under "Verify" in `EXTENSIONS.md`,
  run again after a pi upgrade, can.
- The relative imports of the extension need the sibling skill folders next
  to it; `EXTENSIONS.md` says so.

## Proof

- `sh tests/smith-ctx-pi/scripts/external-write-guard.sh`: prints
  `PASS: pi external-write-guard`; before the extension exists it fails.
- `sh tools/test/run.sh --all`: prints `ALL PASS`.

## Definition of done

What the repository requires of every change:

- Formatters, linters and tests pass (`smith-dev/SKILL.md`, "Code Quality").
- `/smith-preflight` gives GO (`smith-preflight/SKILL.md`).
- `/smith-review` reports converged and its receipt is recorded
  (`smith-review/SKILL.md`, steps 5 and 6).
- Commit messages, branch name and pull request body follow
  `smith-style/SKILL.md` and `smith-gh-pr/SKILL.md`.
- This plan matches what was built.

## Addition of 2026-12-18

The extension asks the coordinator in an Orca worker's session; the order of
work and the proof are in `lib/coordinator-ask.mjs/plan.md`.
