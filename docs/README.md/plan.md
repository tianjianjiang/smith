# Plan: README.md consistent with the repository (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## 2026-12-15: README.md revised whole

### Files that change

- `README.md`: no number of skills or tools (the feature bullet that claims
  support for a number of tools is deleted); "Core" is the always-loaded list of `AGENTS.md`;
  `smith-ctx-pi` is in the catalog; `.deprecated/` in the structure
  overview; "Platform Compatibility" and the references only it cited are
  gone; the two remaining references are renumbered 1 and 2.
- `docs/README.md/`: these documents and the ADRs.

### Order of work

1. `docs(README.md): add intent, spec, plan and ADRs for the revision`.
2. `docs(README.md): revise for consistency with the repository`: the
   change; Proof commands 1 to 7 are run at `origin/main` first and show the
   old text.

### Risks

- A reader who used the tool list loses it. The repository supports Claude
  Code and pi (`smith-ctx-claude`, `smith-ctx-pi`).
- The stack: this change sits on the change of `AGENTS.md`. The README
  describes the always-loaded list and the deleted section of that file, so
  it merges after it.

### Proof

Run in the repository root; `D` is a folder made by `mktemp -d`. Each
command prints the old text when run on `README.md` from `origin/main`.

1. `grep -n -i -E '[0-9]+\+? +([a-z]+ +){0,2}(skills|total|tools)' README.md`
   prints nothing.
2. `ls -d smith-*/ | tr -d / | sort > $D/f; sed -n '/^| \*\*Core/,/^| \*\*Other/p' README.md | grep -o -E 'smith-[a-z0-9]+(-[a-z0-9]+)*' | sort > $D/r; diff $D/f $D/r`
   prints nothing.
3. `grep '^\*\*Always loaded' AGENTS.md | grep -o -E 'smith-[a-z0-9]+(-[a-z0-9]+)*' | sort > $D/a; grep '^| \*\*Core' README.md | grep -o -E 'smith-[a-z0-9]+(-[a-z0-9]+)*' | sort > $D/c; diff $D/a $D/c`
   prints nothing.
4. `for s in $(ls .deprecated | grep '^smith-'); do grep -n "$s" README.md; done`
   prints nothing; `grep -c '\.deprecated/' README.md` prints `1`.
5. `grep -n -i -E 'Platform Compatibility|Kiro|Cursor|Antigravity' README.md`
   prints nothing.
6. `grep -o -E '\(#ref-[0-9]+\)' README.md | tr -d '(#)' | sort -u > $D/a; grep -o -E 'id="ref-[0-9]+"' README.md | tr -d '"' | sed 's/id=//' | sort -u > $D/b; diff $D/a $D/b`
   prints nothing.
7. ``grep -o -E '`[a-z.][A-Za-z0-9_./-]*/[A-Za-z0-9_./-]*`' README.md | tr -d '`' | grep -v -E '^\.(git|serena)/' | sort -u | while read p; do [ -e "$p" ] || echo MISSING $p; done``
   prints nothing.
8. `git diff -U0 origin/main -- README.md | grep -E '^[-+].*skill-router'`
   prints nothing.
9. `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0 and
   `sh tools/test/run-affected.sh origin/main` ends with no failure.

### Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-22: README.md becomes a front page

### Files that change

- `README.md`: the front page, in the order of `spec.md` section 2026-12-22;
  the hook table, the overview, the structure and the format sections leave
  it.
- `smith-ctx-claude/references/HOOKS.md`: an overview row for each registered
  hook that lacked one (the eight hooks of `smith-ctx-claude/scripts/` that
  only `smith-mode-plan-claude/references/HOOKS.md` listed).
- `smith-git/references/HOOKS.md`, `smith-serena/references/HOOKS.md`,
  `smith-standards/references/HOOKS.md`, `smith-ctx-claude/REFERENCE.md`,
  `smith-ctx-claude/review-orchestration-config.json`,
  `smith-ctx-claude/skill-read-config.json`,
  `smith-standards/coined-shorthand-config.json` and `smith-style/SKILL.md`: the
  pointer to "the README hook table" now names `hooks.json` and the reference.
- `tests/smith-ctx-claude/hooks.json.sh`: checks `hooks.json` and the overview
  rows of the four owners both ways.
- `tests/README.md.sh`: new; carries out the scenarios of `spec.md`.
- `docs/README.md/`: these documents and the ADRs of 2026-12-18 and 2026-12-22.
- The description of the GitHub repository changes after the merge, outside
  the pull request, to the paragraph under the quotation.

### Order of work

1. `docs(README.md): add intent, spec, plan and ADRs for the front page`.
2. `docs(README.md): make the README a front page`: `tests/README.md.sh` is
   written first and fails on the README of `origin/main`; then the README,
   the moved table and the pointers; the test passes.

### Risks

- The hook table leaves with its test: `tests/smith-ctx-claude/hooks.json.sh`
  no longer reads the README, so a hook added to `hooks.json` without a row in
  its owner's overview fails the test.
- `smith-mode-plan-claude/references/HOOKS.md` still lists eight hooks whose
  scripts belong to `smith-ctx-claude`; it is not one of the four owners the
  test reads, and is left as it is.
- The install line for pi skills is the `skills` setting of pi, which the
  repository does not document elsewhere.

### Proof

Run in the repository root.

1. `sh tests/README.md.sh` on `origin/main`'s README prints a `FAIL:` line;
   on the branch it prints `PASS: README.md`.
2. `sh tests/smith-ctx-claude/hooks.json.sh` prints `PASS: hooks.json`; it
   fails on a registered script without an overview row and on a row without
   a registered script.
3. `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0 (the pointer
   in `smith-style/SKILL.md` changed).
4. `sh tools/test/run.sh` ends with no failure, and
   `sh tools/test/run.sh --all` ends with no failure.
5. `git grep -n 'README.md" "Hooks"\|README hooks\|README "Hooks"\|Registered hooks' -- ':!docs'`
   prints nothing.

### Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
