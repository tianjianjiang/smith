# Hooks Reference — smith-standards

Detailed behavior for the guard hook whose script lives under
`smith-standards/scripts/`. See the repo root `README.md` "Hooks" section for
the cross-skill summary table, the full `settings.json` registration block,
and the manual verification checklist. `smith-ctx-claude/references/HOOKS.md`
and `smith-git/references/HOOKS.md` cover hooks owned by those skills.

## Overview

| Hook | Event (matcher) | Blocks / Advisory |
|---|---|---|
| `inline-comment-lint.mjs` | PreToolUse (`Edit\|Write\|NotebookEdit`) | Advisory: flags any inline comment added to a code file |

## inline-comment-lint

**inline-comment-lint** (`smith-standards/scripts/inline-comment-lint.mjs`, the
Claude Code adapter of the core `smith-standards/scripts/lib/inline-comments.mjs`;
the pi adapter is `smith-ctx-pi/scripts/inline-comment-lint.mjs`)
— PreToolUse guard (matcher `Edit|Write|NotebookEdit`) that, for code files
only, counts the **comment blocks** a single edit adds and emits an
**advisory** reminder of the "Inline Comments" rule of `smith-standards/SKILL.md`
(NEVER add inline comments) when ANY inline comment is detected. Advisory only — it never blocks.
Supported languages: Python, Bash, JavaScript/TypeScript, C/C++ (17 file
extensions: .js, .mjs, .cjs, .ts, .mts, .cts, .tsx, .jsx, .c, .h, .cc, .cpp,
.hpp, .py, .sh, .bash, .zsh). By design
it detects only full-line comments — trailing comments and cross-line constructs
(multi-line template literals, block comments spanning lines) are intentionally
NOT parsed, keeping the heuristic simple until a real per-language linter
replaces it. Shebangs are exempt (scripts only); config, `.md`, and `.json`
files are out of scope.

Test suite: `tools/test/run.sh`.

## inline-comment-lint.ast-grep.yml (optional)

`smith-standards/scripts/inline-comment-lint.ast-grep.yml` is a set of
[ast-grep](https://ast-grep.github.io/) rules that flag every comment of a
code file, in place of the full-line heuristic of the hook above. Run it by
hand on a block of generated code:

```sh
ast-grep scan -r smith-standards/scripts/inline-comment-lint.ast-grep.yml «file or folder»
```

- Version: tested with ast-grep 0.51.0.
- Languages: JavaScript, Python, Bash and YAML; each rule has its own
  `language`, so ast-grep picks the rule from the file extension.
- Allowed, not flagged: a shebang line in JavaScript, Python and Bash; an
  `eslint` directive in JavaScript; a `noqa`, `type:`, `pragma`,
  `pyright:`, `ruff:` or `fmt:` directive in Python; a `shellcheck`
  directive in Bash.
- Optional: no hook and no CI job runs it, and nothing requires it to be
  installed. Its test,
  `tests/smith-standards/scripts/inline-comment-lint.ast-grep.sh`, runs
  `npx -y -p @ast-grep/cli@0.51.0 ast-grep` when ast-grep is not installed,
  and fails when neither is available.
