---
name: smith-tests
description: Testing standards and test-driven development (TDD). Use when writing or running tests, fixing a bug with a failing test first, or organizing test files.
---

# Testing Standards

**Prerequisites:** @smith-principles/SKILL.md, @smith-standards/SKILL.md, `@smith-python/SKILL.md`

Pointers in this file need the smith-axiom skills; if one is not loaded, stop and ask the user.

## CRITICAL

- Mirror source structure: `foo/bar/xyz.py` → `tests/unit/foo/bar/test_xyz.py`
- Use pytest functions (not classes) - see `@smith-python/SKILL.md`
- Separate unit (`tests/unit/`) and integration (`tests/integration/`) tests
- Use the virtual env runner for pytest (`poetry run` or `uv run`)
- Write tests before implementation (TDD)
- Run proactively after code changes, without waiting to be asked, every
  changed test and every test that depends, directly or transitively, on the
  changed code; run the full suite only when that set cannot be determined
  for certain
- Run the module's quality gate before reporting completion — linting, type checks, and tests (`make quality` > project CI script > run individually; see `@smith-dev/SKILL.md` Pre-PR Quality Gates)
- Run explicit test paths instead of `pytest -m "not integration"` when the folder structure is mirrored — that flag causes import conflicts
- Mock only true external boundaries (LLM, network, DB, clock) — never the branch/unit under test itself; a test that mocks the code path it claims to cover is a false green (the test-masking trap; see `@smith-validation/SKILL.md` Bugfix Discipline)
- In tests prefer descriptive and meaningful phrases (DAMP) over DRY: each case writes its own fixture and expected output in full and reads as a complete specification; name only values that are true invariants of the logic under test; duplication is acceptable when it keeps each case independently understandable.
- For a bugfix, write a test that reproduces the real failure FIRST and watch it fail (red) before fixing — write the test to match the real bug, not to fit the fix
- For a change to a SKILL.md, or to a script or hook a skill tells agents to run, the tests that come first are the steps of "Quality Assurance for a Skill Change" in `@smith-skills/SKILL.md` — load that skill and follow them instead of the pytest rules in this section

## Test Organization

**Unit**:
- Location: `tests/unit/`
- Characteristics: Mock dependencies (external boundaries only — never the unit under test; see CRITICAL above), fast

**Integration**:
- Location: `tests/integration/`
- Characteristics: Real services, `@pytest.mark.integration`

## TDD Workflow

0. **Bugfix only**: reproduce the real failure as a failing regression test first (drive the real code path; mock only true externals) — see `@smith-validation/SKILL.md` Bugfix Discipline
1. **Understand**: Read existing test patterns
2. **Design**: Write failing tests defining expected behavior
3. **Implement**: Write minimal code to pass tests
4. **Verify**: Run tests, validate coverage
5. **Refactor**: Improve code while keeping tests green

## Environment Configuration

- `tests/conftest.py` disables tracking (OPIK, etc.)
- Virtual env runners load `.env` automatically
- Use `.env.example` as template (NEVER commit `.env`)

## Claude Code Plugin Integration

**When pr-review-toolkit is available:**

- **pr-test-analyzer agent**: Analyzes behavioral coverage, identifies critical gaps
- Rates test gaps 1-10 (10 = critical, must add)
- Trigger: "Check if the tests are thorough" or use Agent tool

## Test-and-Fix Loop

One round is test → implement → run the tests; its objective specification is `@smith-axiom-objective/SKILL.md#objective-specification-v0.2.0-sha256-e4b3cd687912862424578d7c4c08d5fee67187a1f1bbfd223eab139554cf9aca` and its stopping rule `@smith-axiom-objective/SKILL.md#stopping-rule-v0.3.0-sha256-27f71975fd665a3e76227160550cc5e26fa693ce8832a93f1c78e220d9071fe7`; its own criterion is that every test passes.

## Related

- `@smith-python/SKILL.md` - Python testing patterns (pytest functions)
- `@smith-playwright/SKILL.md` - Playwright failure monitoring
- `@smith-dev/SKILL.md` - Development workflow (quality gates)
- `@smith-validation/SKILL.md` - Bugfix Discipline: trace the real path, reproduce first
- @smith-principles/SKILL.md - Core principles

## Before You Finish

**Run tests** with the project's virtual env runner: every changed test and
every test that depends, directly or transitively, on the changed code, or
the project's full suite when that set cannot be determined for certain:
```shell
VENV_RUNNER pytest «reachable unit test paths» -v
VENV_RUNNER pytest «reachable integration test paths» -v
```
In the usual layout the full suite is both folders:
```shell
VENV_RUNNER pytest tests/unit/ -v
VENV_RUNNER pytest tests/integration/ -v
```

`VENV_RUNNER` = `poetry run`, `uv run`, etc. — check project CLAUDE.md or `pyproject.toml`.

**Success criteria:**
- All new functionality has tests
- Test names follow project conventions
- Tests are isolated and deterministic
- No regressions in existing tests
