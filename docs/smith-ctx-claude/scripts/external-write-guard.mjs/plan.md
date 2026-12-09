# Plan: external-write-guard gaps

> What is asked for, in `intent.md`; what must hold, in `spec.md`; the
> decisions, in `adr/`.

## Files that change

- `smith-ctx-claude/scripts/external-write-guard.mjs`: reason text; a
  helper that looks through `timeout`, `exec`, `builtin`, `noglob` and `rtk`;
  the stdin-shell and ANSI-C refusals; one spelling-tolerant test for `gh`
  used by all three places that used `MENTIONS_GH`.
- `tests/smith-ctx-claude/scripts/external-write-guard.sh`: the cases
  of `spec.md`.
- `smith-ctx-claude/references/HOOKS.md`: the `external-write-guard`
  paragraph (the new `ask` situations and wrappers).
- `docs/smith-ctx-claude/scripts/external-write-guard.mjs/`: these documents.

## Order of work

1. Commit these documents.
2. Add the cases to the test; run
   `sh tests/smith-ctx-claude/scripts/external-write-guard.sh`; the new
   cases fail on the current hook.
3. Change the reason text first (smallest risk), then the wrapper
   unwrapping, then the stdin-shell, ANSI-C and spelling refusals, each
   until the test passes.
4. Update `HOOKS.md`.
5. Run the repository's test runner.
6. Ship with `/smith-ship`.

## Risks

- A new `ask` interrupts ordinary work: limited to commands that mention
  `gh` and read a shell from standard input or hold `$'…'`; `spec.md`
  §stdin-shell-spared and §wrappers-spared cover the spared cases.
- Looking through a wrapper reads its flags: an unknown `timeout` flag could
  hide the command; the unwrapped text then fails to match and the old
  behaviour (silent) remains for that form.
- A write read from a script file stays unseen (`intent.md`, Out of scope).

## Proof

- `sh tests/smith-ctx-claude/scripts/external-write-guard.sh`: prints
  `PASS: external-write-guard`; before the change the new cases fail.
- `sh tools/test/run.sh --all`: prints `ALL PASS`.
- `printf '%s' '{"tool_name":"Bash","tool_input":{"command":"timeout 5 gh pr comment 1 --body hi"}}' | node smith-ctx-claude/scripts/external-write-guard.mjs`:
  prints a `deny` decision.

## Definition of done

What the repository requires of every change:

- Formatters, linters and tests pass (`smith-dev/SKILL.md`, "Code Quality").
- `/smith-preflight` gives GO (`smith-preflight/SKILL.md`).
- `/smith-review` reports converged and its receipt is recorded
  (`smith-review/SKILL.md`, steps 5 and 6).
- Commit messages, branch name and pull request body follow
  `smith-style/SKILL.md` and `smith-gh-pr/SKILL.md`.
- This plan matches what was built.

## 2026-12-09: host dialog and one-time approval

### Files that change

- `smith-guidance/scripts/lib/` (new home of the core): `external-write.mjs`
  (classification of a call, the call text and key, the decisions),
  `write-preview.mjs` (rewritten: the preview text), `write-approval.mjs`
  (the one-time approval store); and, moved from
  `smith-ctx-claude/scripts/lib/` with their history, `write-payload.mjs`,
  `write-signatures.mjs`, `gh-command.mjs`, `gh-writes.mjs`.
- `smith-ctx-claude/scripts/external-write-guard.mjs`: becomes the thin
  adapter (mode, `ask`, `deny`, `allow`).
- `smith-ctx-claude/scripts/external-write-approval.mjs` (new): the
  PostToolUse hook on `AskUserQuestion`.
- `smith-ctx-claude/scripts/lib/typed-ship-or-review.mjs` (new): the part of
  the old `write-preview.mjs` that the `fixed in «SHA»` exemption still
  needs; the rest of the transcript reply check is removed.
- `smith-ctx-claude/scripts/attribution-guard.mjs` and
  `smith-ctx-claude/scripts/skill-load-gate.mjs`: the import path of
  `gh-command.mjs` only.
- `tests/smith-ctx-claude/scripts/external-write-guard.sh` (rewritten),
  `tests/smith-ctx-claude/scripts/external-write-approval.sh` and
  `tests/smith-guidance/scripts/lib/external-write.sh` (new).
- `smith-ctx-claude/references/HOOKS.md`: the `external-write-guard`
  section, and the registration of the new PostToolUse hook.
- `smith-ctx-claude/SKILL.md` (the section "External Writes") and
  `README.md` (the hook table): the sentences that named the transcript
  reply check. `smith-guidance/SKILL.md` names no mechanism and stays.
- `docs/smith-ctx-claude/scripts/external-write-guard.mjs/`: these documents.

### Order of work

1. Commit these documents.
2. Write the tests of `spec.md` (2026-12-09 section); run them; they fail.
3. Move the libraries, add the core and the preview, then the approval
   store, then the two adapters, each until its tests pass.
4. Rewrite the `HOOKS.md` section.
5. Run the repository's test runner.
6. Ship with `/smith-ship`; the pi adapter is the second layer of the stack.

### Risks

- The shape of `tool_response.answers` of `AskUserQuestion` is read from the
  host and can change; the hook records nothing when it cannot find the
  selected label, so a change fails closed (the write is denied again).
- A long preview in a dialog; the dialog of the host shows the reason as it
  is, and the text part is never cut, since the user must see all of it.
- A moved library breaks another hook's import; the two importers are
  changed in the same commit and the full runner covers them.
- `-p` runs have no dialog: the host refuses the `ask` (see `intent.md`).
- `dontAsk` denies `AskUserQuestion`, so the guard denies there without a
  question; a change of that host behaviour would need `§dontask-deny` read
  again.

### Proof

- `sh tests/smith-guidance/scripts/lib/external-write.sh`,
  `sh tests/smith-ctx-claude/scripts/external-write-guard.sh` and
  `sh tests/smith-ctx-claude/scripts/external-write-approval.sh`: each prints
  `PASS`; before the change they fail.
- `printf '%s' '{"tool_name":"Bash","cwd":"/","permission_mode":"default","tool_input":{"command":"gh pr comment 1 --body hi"}}' | node smith-ctx-claude/scripts/external-write-guard.mjs`:
  prints an `ask` decision whose reason holds `Call:`.
- The same input with `"permission_mode":"bypassPermissions"`: prints a
  `deny` decision whose reason holds `Approve once`.
- `sh tools/test/run.sh --all`: prints `ALL PASS`.

### Definition of done

What the repository requires of every change:

- Formatters, linters and tests pass (`smith-dev/SKILL.md`, "Code Quality").
- `/smith-preflight` gives GO (`smith-preflight/SKILL.md`).
- `/smith-review` reports converged and its receipt is recorded
  (`smith-review/SKILL.md`, steps 5 and 6).
- Commit messages, branch name and pull request body follow
  `smith-style/SKILL.md` and `smith-gh-pr/SKILL.md`.
- This plan matches what was built.
