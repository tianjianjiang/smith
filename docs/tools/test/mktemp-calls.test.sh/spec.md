# Bare scratch call check — Spec (the contract)

Status: proposed on 2026-12-18. The why is in `intent.md`; the decision is
`docs/tools/test/adr/2026-12-18-explicit-mktemp-template.md`. The code and the
test are `tools/test/mktemp-calls.test.sh`; the data are
`tools/test/mktemp-calls.allowlist` and
`tools/test/fixtures/mktemp-calls/planted.tsv`.

## §unlisted-call-fails

**EARS**: If a tracked file under `tests/` or `tools/test/`, or a `*.test.sh`,
calls `mktemp`, `mktemp -d` or `mktemp -t` without a name template and no
allowlist line covers it, then the check shall print `UNALLOWED «path»:«line»`
and exit non-zero.

**GWT**:
- Given a repository with one planted bare call and an empty allowlist
- When the check runs
- Then it prints `UNALLOWED` for that line and fails.

## §stale-entry-fails

**EARS**: If an allowlist line covers no call, or more than one, then the check
shall print `STALE` or `AMBIGUOUS` for it and exit non-zero.

**GWT**:
- Given an allowlist line whose text no file contains
- When the check runs
- Then it prints `STALE allowlist entry` for that line and fails.

## §templated-call-passes

**EARS**: The check shall accept a call with a name template, and a stand-in
listed in the allowlist with its reason.

**GWT**:
- Given only calls with a template and the listed stand-ins
- When the check runs
- Then it prints `PASS` and the count of allowlisted lines.
