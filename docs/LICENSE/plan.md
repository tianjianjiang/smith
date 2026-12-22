# Plan: an open-source license for the repository

> What is asked for, in `intent.md`; what must hold, in `spec.md`; the
> decision, in `adr/`.

## Files that change

- `LICENSE` (new): the MIT License text of GitHub's template, with the year and
  the holder filled in.
- `tests/LICENSE.sh` (new).
- `docs/LICENSE/`: these documents.

No other file changes. The existing statements of the license (`README.md`,
the `license:` front matter of three skills, `smith-mode-plan-claude/LICENSE`)
say MIT or hold an MIT text already; none says that the repository has no
license.

## Order of work

1. Commit these documents.
2. Write `tests/LICENSE.sh`; run it; it fails because `LICENSE` does not exist.
3. Add `LICENSE` until the test passes.
4. Run the repository's test runner.
5. Ship with `/smith-ship`.
6. After the merge, check the license GitHub reports.

## Risks

- GitHub changes the wording of its template: the comparison in the test fails
  and shows the difference; the file is then updated to the new template.
- The test compares with the template over the network: where `gh` is missing
  or cannot reach GitHub, that one comparison is skipped and says so; the other
  checks run offline.
- The copyright line names a holder or a year that is not intended: the line is
  one line of the file and is changed in place before the merge.

## Proof

- `sh tests/LICENSE.sh` prints `PASS: LICENSE`; before the file exists it
  fails.
- `gh api licenses/mit --jq .body` and `LICENSE` differ only in the copyright
  line: `diff <(gh api licenses/mit --jq .body) LICENSE` prints one changed
  line, from `Copyright (c) [year] [fullname]` to the filled line.
- After the merge, `gh repo view --json licenseInfo` prints `"key":"mit"`.
- `sh tools/test/run.sh --all` prints `ALL PASS`.

## Definition of done

What the repository requires of every change:

- Formatters, linters and tests pass (`smith-dev/SKILL.md`, "Code Quality").
- `/smith-preflight` gives GO (`smith-preflight/SKILL.md`).
- `/smith-review` reports converged and its receipt is recorded
  (`smith-review/SKILL.md`, steps 5 and 6).
- Commit messages, branch name and pull request body follow
  `smith-style/SKILL.md` and `smith-gh-pr/SKILL.md`.
- This plan matches what was built.
