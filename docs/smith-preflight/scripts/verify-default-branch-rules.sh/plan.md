# Plan: default-branch-rules probe (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-preflight/scripts/verify-default-branch-rules.sh`: new, the probe.
- `smith-preflight/SKILL.md`: tool grant, live-state line, check entry, check
  paragraph, verdict example and sentence.
- `tests/smith-preflight/scripts/verify-default-branch-rules.sh`: new test.
- `evals/smith-preflight/SKILL.md/cases/`: one behaviour case.
- `docs/smith-preflight/scripts/verify-default-branch-rules.sh/`: these
  documents and three ADRs.

## Order of work

1. Documents, one commit.
2. The failing test.
3. The probe, until the test passes.
4. The `SKILL.md` change and the behaviour case.

## Risks

- `gh` words for "no GitHub repository" are prose; a new wording would read
  as a `FAIL` with its last line, never as a pass.
- A workflow file approximates CI (see `intent.md`).
- The pinned API version is supported for at least 24 months after a newer
  one is released; after its support ends the API answers `410 Gone`
  ([API versions](https://docs.github.com/en/rest/about-the-rest-api/api-versions),
  retrieved 2026-12-24), which reads as a `FAIL`, never as a pass.
- GitHub Enterprise Server 3.19 and 3.20 list only `2022-11-28` as supported
  ([3.19](https://docs.github.com/en/enterprise-server@3.19/rest/about-the-rest-api/api-versions),
  [3.20](https://docs.github.com/en/enterprise-server@3.20/rest/about-the-rest-api/api-versions),
  retrieved 2026-12-24), so the probe would presumably `FAIL` there; not tried.
- The test stubs `gh`, so the `--jq` filter runs only in one case that uses
  `jq`, skipped when `jq` is absent.

## Proof

- `sh tests/smith-preflight/scripts/verify-default-branch-rules.sh` prints
  `PASS: verify-default-branch-rules`; before the probe exists it prints
  `FAIL:`.
- `sh smith-preflight/scripts/verify-default-branch-rules.sh` in this
  repository prints `default-branch-rules PASS — rules apply to main: …`.
- The same in a folder that is not a git checkout prints
  `default-branch-rules N/A:no-github-remote`.
- The behaviour case parses as YAML; it is written and not run, because
  running needs an API key the repository does not hold.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
