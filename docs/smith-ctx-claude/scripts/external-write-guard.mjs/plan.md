# Plan: external-write-guard gaps

> What is asked for, in `intent.md`; what must hold, in `spec.md`; the
> decisions, in `adr/`.

## Files that change

- `smith-ctx-claude/scripts/external-write-guard.mjs`: reason text; a
  helper that looks through `timeout`, `exec`, `builtin`, `noglob` and `rtk`;
  the stdin-shell and ANSI-C refusals; one spelling-tolerant test for `gh`
  used by all three places that used `MENTIONS_GH`.
- `smith-ctx-claude/scripts/tests/external-write-guard.test.sh`: the cases
  of `spec.md`.
- `smith-ctx-claude/references/HOOKS.md`: the `external-write-guard`
  paragraph (the new `ask` situations and wrappers).
- `docs/smith-ctx-claude/scripts/external-write-guard.mjs/`: these documents.

## Order of work

1. Commit these documents.
2. Add the cases to the test; run
   `sh smith-ctx-claude/scripts/tests/external-write-guard.test.sh`; the new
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

- `sh smith-ctx-claude/scripts/tests/external-write-guard.test.sh`: prints
  `PASS: external-write-guard`; before the change the new cases fail.
- `sh smith-ctx-claude/scripts/tests/run.sh --all`: prints `ALL PASS`.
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
