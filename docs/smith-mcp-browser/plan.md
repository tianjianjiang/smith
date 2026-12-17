# Plan: browser MCP skill configuration table and `moz-firefox` (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-mcp-browser/SKILL.md`: `moz-firefox` added to the Playwright MCP
  values with a sub-bullet; table rows 1 and 3 removed and the rest
  renumbered; "four files" and "1–4" follow; a paragraph after the table with
  the reason.
- `smith-mcp-browser/references/SOURCES.md`: new; the dated evidence, because
  a skill file may hold no calendar date or issue reference
  (`smith-ctx-claude/scripts/skill-lint.mjs`). Same place as
  `smith-ctx-claude/references/SOURCES.md`.
- `docs/smith-mcp-browser/`: `intent.md`, `spec.md`, this file.

No decision outlives the change, so there is no `adr/` folder.

## Order of work

1. `docs(smith-mcp-browser): add intent, spec and plan`.
2. `docs(smith-mcp-browser): drop unread mcpServers rows, add moz-firefox`.

## Risks

- A reader of an older Claude Code may find `mcpServers` read from a
  `settings.json`. The skill dates the measurement and names the version.
- `moz-firefox` can change without notice, since the project treats the path as
  non-public. The skill says so and cites the issue.

## Proof

- `git diff origin/main --stat` lists only `smith-mcp-browser/SKILL.md`,
  `smith-mcp-browser/references/SOURCES.md` and `docs/smith-mcp-browser/`.
- `grep -c 'settings.json#mcpServers' smith-mcp-browser/SKILL.md` prints 0.
- `grep -n 'four files\|1–4' smith-mcp-browser/SKILL.md` prints nothing.
- `grep -c '^| [0-9] |' smith-mcp-browser/SKILL.md` prints 2.
- `grep -c '01d957d00167a1b8c6f43c90299e804747facca1' smith-mcp-browser/SKILL.md`
  prints 1, and `grep -c 'issues/37277' smith-mcp-browser/references/SOURCES.md`
  prints 1.
- `node smith-ctx-claude/scripts/skill-lint.mjs smith-mcp-browser/SKILL.md`
  reports 0 findings.
- `grep -c '2026-12-09' smith-mcp-browser/references/SOURCES.md` prints 5 or
  more, and `grep -c '2026-' smith-mcp-browser/SKILL.md` prints 0.
- Measurement, in a folder from `mktemp -d` with `git init`: with
  `{"mcpServers":{"probe":{"type":"stdio","command":"echo","args":["x"]}}}` in
  `.claude/settings.json`, `claude -p "say ok" --setting-sources project
  --model haiku --output-format stream-json --verbose` has `mcp_servers: []` in
  its init message; moved to `.mcp.json`, the init message lists `probe` with
  source `project`.

## Definition of done

- The quality gates of `smith-dev` pass.
- `/smith-preflight` gives GO (`smith-preflight/SKILL.md`).
- The review loop of `smith-review` has converged and its receipt is written.
- The secret scan of `smith-secret-guard-local` is clean.

## 2026-12-17 — Browser hand-off pre-checks and during-hand-off discipline

### Files that change

- `smith-mcp-browser/SKILL.md`: two new bullets in "Interactive Login",
  one clause extending "Verify, don't assume", updated "On a login wall".
- `docs/smith-mcp-browser/`: these documents and one ADR.

### Order of work

1. `docs(smith-mcp-browser): intent, spec, plan and ADR for hand-off pre-checks`
2. The skill change, together with the other skills of this package.

### Risks

- No script or hook enforces these rules; they are natural language.

### Proof

7. `git grep -c 'Confirm the connection before handing off' -- smith-mcp-browser/SKILL.md`
   Expected: 1.
8. `git grep -c 'No browser tool calls during a hand-off' -- smith-mcp-browser/SKILL.md`
   Expected: 1.
9. `git grep -c 'challenge remains after' -- smith-mcp-browser/SKILL.md`
   Expected: 1.
10. `git grep 'snapshot confirms the challenge' -- smith-mcp-browser/SKILL.md`
    Expected: one line in "On a login wall".

### Definition of done

Per `smith-dev`, `smith-preflight` and `smith-review`.
