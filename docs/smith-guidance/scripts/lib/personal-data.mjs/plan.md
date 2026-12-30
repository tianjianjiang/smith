# Plan: personal-data.mjs core

> What is asked for, in `intent.md`; what must hold, in `spec.md`.

## Files that change

- `smith-guidance/scripts/lib/personal-data.mjs` (new): the logic of `smith-ctx-claude/scripts/personal-data-guard.mjs`, exporting `judgePersonalData`.
- `smith-ctx-claude/scripts/personal-data-guard.mjs`: reads the hook input, calls the module, writes the output.
- `smith-ctx-claude/references/HOOKS.md` (and `smith-git/references/HOOKS.md`
  for the hooks of `smith-git`): the paragraph names the module.
- `docs/smith-guidance/scripts/lib/personal-data.mjs/`: these documents.

## Order of work

1. Commit these documents.
2. Capture the hook's output on a fixed list of inputs.
3. Move the logic into the module; the hook becomes an adapter.
4. Run the unchanged hook test and the capture again.

## Risks

- The adapter and the module could differ in a case the test and the capture
  do not hold; the capture covers a fixed list only.
- The configuration file, the home directory and the source note are parameters: each harness gives its own. The matcher `protected-text.mjs` moved beside it from `smith-ctx-claude/scripts/lib/` (a pure move).

## Proof

- `sh tests/smith-ctx-claude/scripts/personal-data-guard.sh` prints `PASS` before and after the move.
- The capture of the hook on the fixed list is identical before and after.

## Definition of done

What the repository requires of every change:

- Formatters, linters and tests pass (`smith-dev/SKILL.md`, "Code Quality").
- `/smith-preflight` gives GO (`smith-preflight/SKILL.md`).
- `/smith-review` reports converged and its receipt is recorded
  (`smith-review/SKILL.md`, steps 5 and 6).
- Commit messages, branch name and pull request body follow
  `smith-style/SKILL.md` and `smith-gh-pr/SKILL.md`.
- This plan matches what was built.

## 2026-12-30: the public signature may be written to a file

### Files that change

- `smith-guidance/scripts/lib/personal-data.mjs`: leaves the signature out before the check, and names it in the refusal.
- `smith-ctx-claude/scripts/personal-data-guard.mjs` and `smith-ctx-pi/scripts/personal-data-guard.mjs`: name the key of the written text for the file-write tools of each harness.
- `tests/smith-ctx-claude/scripts/personal-data-guard.sh` and `tests/smith-ctx-pi/scripts/personal-data-guard.sh`: the new cases.
- `smith-ctx-claude/references/HOOKS.md` and `smith-ctx-pi/references/EXTENSIONS.md`: what the guard does with the signature.
- `docs/smith-guidance/scripts/lib/personal-data.mjs/` and `docs/smith-ctx-pi/scripts/personal-data-guard.mjs/spec.md`: the documents.
- `docs/smith-secrets/intent.md` (one exception to its first constraint), `docs/smith-secrets/spec.md` (SEC-2 and SEC-6), `docs/smith-secrets/plan.md` (Proof), `smith-secrets/SKILL.md` and `evals/smith-secrets/SKILL.md/`: the signature is not personal data, with two behaviour cases.

### Order of work

1. Add the cases to both tests. The allowed cases fail, and the blocked cases pass.
2. Change the core, the adapters, the refusal and the two references, in the same pull request as the tests.
3. Change the intent of `smith-secrets`, in its own pull request.
4. Change the spec of `smith-secrets`, in its own pull request.
5. Write the two behaviour cases, then change `smith-secrets/SKILL.md`, in one pull request.

### Risks

- An error in the core lets a Claude Code call run unchecked. The new code therefore reads a value only when it is text.
- A longer name that ends in the user's whole name, after a space, holds the signature. It passes unless the longer name is itself a protected string.

### Proof

- Both tests print `PASS`. They use an invented identity. Together they cover every case that `§public-signature` and `§all-else-judged` list.
- `sh tools/test/run.sh --all` passes.
- The behaviour case `public-signature-allowed` passes with the change to `smith-secrets/SKILL.md` and fails without it, and `private-address-still-refused` passes with both versions. This is a paid run and is outstanding. Until then the behaviour of the skill is not proven.
