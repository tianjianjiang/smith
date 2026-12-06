# Spec: hook input of the wrong shape is reported

Decision: [2026-12-06-wrong-shape-fails-open](adr/2026-12-06-wrong-shape-fails-open.md).
Authoritative code: `smith-git/scripts/lib/hook-utils.mjs` (`readHookInput`).
Test: `smith-git/scripts/tests/hook-utils.test.sh`.

## Requirements

### HI-1

When the hook input is valid JSON but not a JSON object, `readHookInput`
shall return `null` and write one line beginning `hook input unreadable:` to
standard error.

- Given standard input holding `[]`, `null`, `5` or `"text"`
- When `readHookInput` runs
- Then it returns `null` and standard error holds one line that starts with
  `hook input unreadable: not a JSON object`.

### HI-2

When the hook input is a JSON object, `readHookInput` shall return it and
write nothing to standard error.

- Given standard input holding `{"tool_name":"Bash"}`
- When `readHookInput` runs
- Then it returns that object and standard error is empty.

### HI-3

When the hook input is not valid JSON, `readHookInput` shall keep its
existing note and return `null`.

- Given standard input holding `not json`
- When `readHookInput` runs
- Then it returns `null` and standard error is exactly
  `hook input unreadable: SyntaxError after reading 8 characters`.

### HI-4

`smith-ctx-claude/scripts/askuserquestion-arity.mjs` shall read its input
through `readHookInput` and keep its decisions: block more than one
question, allow everything else, exit 0 on bad input.

- Given standard input `[]`
- When `askuserquestion-arity.mjs` runs
- Then it exits 0, writes the HI-1 note to standard error and blocks nothing;
  the cases of `smith-ctx-claude/scripts/tests/askuserquestion-arity.test.sh`
  still pass.
