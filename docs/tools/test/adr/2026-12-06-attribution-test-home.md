---
status: accepted
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-attribution-test-home — The merged attribution test sits with its subject, and the probe script is named after its object

In the context of two tests that run `smith-style/scripts/attribution.sh` and a live-state command of `smith-preflight/SKILL.md` that becomes a script, facing a plan that says only that the tests merge and only the folder of the script, the decision is to put the merged test in `smith-style/scripts/tests/attribution.test.sh` and to name the script `smith-preflight/scripts/verify-review-receipt.sh`, and against keeping the test in `smith-ctx-claude/scripts/tests/` and against the verb `check`, to achieve a test at the path of its subject and a name from the approved verbs, accepting that the merged test depends on two files of `smith-ctx-claude/scripts/`.

**Context.** Two tests ran `smith-style/scripts/attribution.sh`, one in `smith-ctx-claude` and one in `smith-style`, and the plan names only that they merge. The live-state command of `smith-preflight/SKILL.md` that prints the review receipt verdict becomes a script, and the plan names only the folder, `smith-preflight/scripts/`.

**Decision drivers.** `docs/tools/test/spec.md` §names-say-what: a test mirrors its subject and carries its name; a tool's name is a verb from `run`, `select`, `verify` and `validate`, then its object. The least change: no new folder, and the existing sibling `smith-preflight/scripts/anchor-signatures.sh` already gives the shape of a script that `SKILL.md` calls.

**Considered options.**

- The merged attribution test stays in `smith-ctx-claude/scripts/tests/`. Pro: the stamper it also runs is there. Con: its subject is a script of `smith-style`.
- The merged test goes to `smith-style/scripts/tests/`. Pro: owner of the subject; stack four's mirrored path `tests/smith-style/scripts/` follows. Con: the test runs a stamper and a library of `smith-ctx-claude`.
- The probe script is named `check-review-receipt.sh`. Con: `check` is not among the approved verbs.
- The probe script is named `verify-review-receipt.sh`. Pro: approved verb, and its object is the receipt that `review-receipt.mjs` writes.

**Decision outcome.** `smith-style/scripts/tests/attribution.test.sh` for the merged test, and `smith-preflight/scripts/verify-review-receipt.sh` for the probe, whose test is `smith-preflight/scripts/tests/verify-review-receipt.test.sh`.

**Consequences.** The merged test depends on two files of `smith-ctx-claude/scripts/`, which stack four's runner declares like any other dependency.
