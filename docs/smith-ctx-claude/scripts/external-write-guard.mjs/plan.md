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

## 2026-12-16: a `gh api` write of pull request text is refused

### Files that change

- `smith-guidance/scripts/lib/gh-command.mjs`: which `gh api` calls are
  pull request text with a declared command, and that command.
- `smith-guidance/scripts/lib/gh-writes.mjs`: such a call is an external
  write.
- `smith-guidance/scripts/lib/external-write.mjs`: the result carries
  `denials`.
- `smith-guidance/scripts/lib/write-preview.mjs`: `deniedReason`.
- `smith-ctx-claude/scripts/external-write-guard.mjs` and
  `smith-ctx-pi/scripts/external-write-guard.mjs`: refuse a result with
  `denials` before any other decision.
- `tests/smith-guidance/scripts/lib/external-write.sh`,
  `tests/smith-ctx-claude/scripts/external-write-guard.sh`,
  `tests/smith-ctx-pi/scripts/external-write-guard.sh`: the cases of `spec.md`.
- `smith-ctx-claude/references/HOOKS.md` and
  `smith-ctx-pi/references/EXTENSIONS.md`: the new decision.
- `docs/smith-ctx-claude/scripts/external-write-guard.mjs/`: these documents
  and `adr/2026-12-16-gh-api-pr-text-deny.md`. The change sits in the core
  and in both adapters; the folder of this guard already holds the core's
  decisions (`adr/2026-12-09-neutral-core-home.md`), so no folder under
  `docs/smith-guidance/scripts/lib/` is created.

### Order of work

1. Commit these documents.
2. Change the cases of the three tests and add the new ones; run them; the
   new and changed cases fail on the current code.
3. Core: the table of endpoints and mutations, `denials`, `deniedReason`.
4. The two adapters.
5. `HOOKS.md` and `EXTENSIONS.md`.
6. Run the three tests, then the affected and full runners.
7. Ship with `/smith-ship`.

### Risks

- A `gh api` call of an older habit is now refused where it was approved
  once: intended; the reason names the command.
- `PATCH issues/«n»` cannot tell a pull request from an issue: the reason
  says that no command is declared for an issue.
- A pull request created, edited or merged through `gh api` was silent
  before; it is now refused. A call the table does not list stays as it was.
- A command named in a reason that its signature does not declare: the
  commands of the reason texts are checked against the signatures in
  `smith-style/scripts/attribution-signatures.json`, flag by flag.

### Proof

- `sh tests/smith-guidance/scripts/lib/external-write.sh`,
  `sh tests/smith-ctx-claude/scripts/external-write-guard.sh` and
  `sh tests/smith-ctx-pi/scripts/external-write-guard.sh`: each prints
  `PASS`; before the change each fails.
- `printf '%s' '{"tool_name":"Bash","cwd":"/","permission_mode":"default","tool_input":{"command":"gh api repos/o/r/pulls -f title=t"}}' | node smith-ctx-claude/scripts/external-write-guard.mjs`:
  prints a `deny` decision whose reason holds `gh pr create`.
- `sh tools/test/run-affected.sh origin/main` and `sh tools/test/run.sh --all`:
  print `ALL PASS`.
- The behaviour eval of `smith-skills/SKILL.md` ("Quality Assurance for a
  Skill Change") applies to a change of a SKILL.md body; this change edits
  hooks and a reference, so it does not apply.

### Definition of done

What the repository requires of every change:

- Formatters, linters and tests pass (`smith-dev/SKILL.md`, "Code Quality").
- `/smith-preflight` gives GO (`smith-preflight/SKILL.md`).
- `/smith-review` reports converged and its receipt is recorded
  (`smith-review/SKILL.md`, steps 5 and 6).
- Commit messages, branch name and pull request body follow
  `smith-style/SKILL.md` and `smith-gh-pr/SKILL.md`.
- This plan matches what was built.

## 2026-12-18: a read-only command is not mistaken for a hidden `gh` write

### Files that change

- `smith-guidance/scripts/lib/ansi-c-quote.mjs` (new): the shell-aware scan.
- `smith-guidance/scripts/lib/external-write.mjs`: the hidden-command test uses
  the scan and a `gh` word test; the fallbacks keep the old text test.
- `tests/smith-ctx-claude/scripts/external-write-guard.sh` and
  `tests/smith-ctx-pi/scripts/external-write-guard.sh`: the new cases.
- This folder: `intent.md`, `spec.md`, `plan.md`, one ADR.

### Order of work

1. Add the failing cases to both tests; run them against the old code.
2. Add the scan and use it in the core.
3. Run the two tests, the approval test, then the verdict comparison.
4. Commit documents, then ship with `/smith-ship`.

### Risks

- A heredoc body with an apostrophe leaves a quote open: the scan then asks,
  as the old text test did.
- A `gh` joined to a hyphen in a real command (for example `gh-pr` run as a
  program) no longer counts as `gh`; it is not the GitHub CLI.

### Proof

- `sh tests/smith-ctx-claude/scripts/external-write-guard.sh` and
  `sh tests/smith-ctx-pi/scripts/external-write-guard.sh`: each prints `PASS`;
  before the change each stops at the dialog "Not fully checked: an ANSI-C
  quoted string".
- Verdict comparison: record every input the Claude Code hook receives while
  its test runs, replay each on a `git archive` of `origin/main` and on the
  change, compare `permissionDecision`. Expected: 255 inputs; ask to ask 146,
  deny to deny 57, silent to silent 46, ask to silent 6 (the new cases).
- `sh tests/smith-ctx-claude/scripts/external-write-approval.sh`: `PASS`.

### Definition of done

What the repository requires of every change:

- Formatters, linters and tests pass (`smith-dev/SKILL.md`, "Code Quality").
- `/smith-preflight` gives GO (`smith-preflight/SKILL.md`).
- `/smith-review` reports converged and its receipt is recorded
  (`smith-review/SKILL.md`, steps 5 and 6).
- Commit messages, branch name and pull request body follow
  `smith-style/SKILL.md` and `smith-gh-pr/SKILL.md`.
- This plan matches what was built.
