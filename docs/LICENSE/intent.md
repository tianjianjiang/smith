# Intent: an open-source license for the repository

## Problem

The repository is public and holds no `LICENSE` file at its root, and GitHub
reports no license for it. Without a license, the default rule of copyright is
that nobody but the author may use, copy or change the files, so a person who
finds the skills has no stated right to use them. The first release of the
composite action waits for this to be settled.

## Proposed outcome

- The root of the repository holds a `LICENSE` file with the text of the MIT
  License.
- GitHub detects the license as MIT.
- The licensing statements that already exist in the repository stay true:
  `README.md` ("License": MIT) and the `license: MIT` front matter of
  `smith-mode-plan/SKILL.md`, `smith-mode-plan-claude/SKILL.md` and
  `smith-sdlc/SKILL.md`.

## Affected users and systems

- People who read, copy or reuse the skills, hooks and scripts.
- The root file `LICENSE` (new) and its test `tests/LICENSE.sh`.
- The first release of the composite action, which waits for this file.

## Constraints

- The text is the MIT License exactly as GitHub's license template gives it,
  with only the year and the copyright holder filled in.
- The change touches no other file than the documents, the test and the
  license file.

## Open questions

- None.

## Out of scope

- A license section in `README.md`: it already holds a "License" section that
  says MIT.
- `smith-mode-plan-claude/LICENSE`: a license file of one skill that already
  exists; its copyright line holds a year and no holder, and it is not changed
  here.
- The `license:` front matter of skills: it already says MIT where present.
- A choice of another license: decided in `adr/2026-12-22-mit-license.md`.
