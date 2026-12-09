# Spec: unreadable or wrong-shape hook input ends the hook with status 1

Decision: [2026-12-06-wrong-shape-fails-open](adr/2026-12-06-wrong-shape-fails-open.md).
Authoritative code: `smith-git/scripts/lib/hook-utils.mjs` (`readHookInput`).
Test: `tests/smith-git/scripts/lib/hook-utils.sh`.

## Requirements

Exit status semantics: https://code.claude.com/docs/en/hooks, "Exit code
output" and "Other exit codes", read 2026-12-09. Status 0 is success and its
standard error is not shown to Claude; status 2 blocks the action on a
blocking event; any other status is a non-blocking error: the action
proceeds and the transcript shows "«hook» hook failed" with the standard
error under it.

### HI-1

When the hook input is valid JSON but not a JSON object, `readHookInput`
shall write one line beginning `hook input unreadable:` to standard error and
end the process with exit status 1.

- Given standard input holding `[]`, `null`, `5` or `"text"`
- When `readHookInput` runs
- Then standard error holds one line that starts with
  `hook input unreadable: not a JSON object`, the process exits 1 and
  `readHookInput` returns nothing.

### HI-2

When the hook input is a JSON object, `readHookInput` shall return it and
write nothing to standard error.

- Given standard input holding `{"tool_name":"Bash"}`
- When `readHookInput` runs
- Then it returns that object and standard error is empty.

### HI-3

When the hook input is empty, unreadable or not valid JSON, `readHookInput`
shall keep its existing note and end the process with exit status 1.

- Given standard input holding `not json`
- When `readHookInput` runs
- Then standard error is exactly
  `hook input unreadable: SyntaxError after reading 8 characters` and the
  process exits 1.

### HI-4

`smith-ctx-claude/scripts/askuserquestion-arity.mjs` shall read its input
through `readHookInput` and keep its decisions: block more than one
question, allow everything else.

- Given standard input `[]`
- When `askuserquestion-arity.mjs` runs
- Then it exits 1 with the HI-1 note on standard error and blocks nothing;
  the other cases of `tests/smith-ctx-claude/scripts/askuserquestion-arity.sh`
  still pass.

### HI-5

When a guard that reads its input through `readHookInput` receives input
that `readHookInput` rejects, the guard shall exit 1 and give no decision:
never exit 2, never allow, ask or deny. This holds for every guard, on every
hook event it is registered for: PreToolUse, PostToolUse, Stop,
SubagentStop, SessionEnd and UserPromptSubmit.

- Given standard input `not json` or `[]`, and the guard's own tool call
  would otherwise be blocked
- When the guard runs
- Then it exits 1, standard output is empty and standard error holds the
  HI-1 or HI-3 note.

Carried out by the test of every guard that has one, under
`tests/smith-ctx-claude/scripts/`, `tests/smith-git/scripts/hooks/` and
`tests/smith-serena/scripts/`, which covers each event: PreToolUse
(`gh-stack-guard`), PostToolUse (`post-merge-pull-reminder`), Stop
(`skill-claim-lint`; `volatile-artifact-guard` is the same script for
SubagentStop and SessionEnd) and UserPromptSubmit (`skill-router`).
`worktree-dirty-guard` has no test of its own; HI-1 and HI-3 cover the
shared reader it calls.

### HI-6

When `smith-ctx-claude/scripts/attribution-guard.sh` receives input that
`readHookInput` rejects, it shall exit 1, as every other guard does, while
it keeps turning any other failure of the guard (an unloadable module, an
unreadable registry) into exit 2.

- Given standard input `not json`
- When `attribution-guard.sh` runs
- Then it exits 1 and standard error holds the HI-3 note.
- Given the guard module is missing
- When `attribution-guard.sh` runs
- Then it exits 2 (the existing case of
  `tests/smith-ctx-claude/scripts/attribution-guard.sh`).
