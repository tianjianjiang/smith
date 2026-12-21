---
status: proposed
date: 2026-12-20
authors: []
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-20-rules-from-json — Rules are read from the API answer

In the context of reading rule names and parameter values for the default branch, facing a `gh ruleset check` output that is prose, the decision is to read the JSON of `gh api repos/{owner}/{repo}/rules/branches/«branch»`, and against parsing the prose of `gh ruleset check --default`, to achieve a stable parse of names and values, accepting that the probe calls the API directly instead of the subcommand.

**Context.** `gh ruleset check --default` reads the same endpoint, has no `--json` flag, and prints parameters as `[key: value]` pairs in which lists of objects appear as Go maps, such as `[map[context:check]]`.

**Decision drivers.** A parse that a release of `gh` does not break; values that can be compared exactly.

**Considered options.**

- Parse the prose of `gh ruleset check --default`. Con: wording and map rendering are not a contract.
- Read the JSON with `gh api`. Con: one more call to learn the default branch.

**Decision outcome.** Chosen option: the JSON, whose keys `type` and `parameters` are documented, because both the names and the values come out of it without parsing prose.

**Consequences.** The probe makes two `gh api` calls with GET, a third when `required_status_checks` is absent, and reduces the answer with the `--jq` of `gh`, so it needs no `jq` binary.
