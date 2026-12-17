---
status: accepted
date: 2026-12-16
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-16-pi-agent-name — The attribution line in pi names the agent Pi

In the context of the `Assisted-by:` line for commits and pull request text written in pi, facing a model-source format `«AGENT_NAME»:«MODEL_VERSION»`, the decision is for `Pi:«model id»`, with the model id from `PI_MODEL`, and against `Claude:«model id»` and against a provider-qualified id, to achieve a line that names the tool that assisted, accepting that a model served through a router is named as pi selected it.

**Context.** The attribution format of `smith-style/SKILL.md` is `Assisted-by: «AGENT_NAME»:«MODEL_VERSION»`; the Linux kernel text that the format follows defines AGENT_NAME as "the name of the AI tool or framework" (torvalds/linux commit 78d979db6cef; later simplified in 816d9992d9ed and removed in 1e035297ffda). Pi sets `PI_MODEL` and `PI_PROVIDER` in the shell it runs; they name the model pi selected, not the upstream model of a router.

**Decision drivers.** The line names the tool, as its definition says; a source that hard-codes the Claude name would be wrong for another provider; the value must pass the format check of `smith-style/scripts/attribution.sh`.

**Considered options.**

- `Pi:«model id»`. Pro: names the tool; the model id passes the existing format.
- `Claude:«model id»`. Con: wrong for a model of another provider and names a different tool.

**Decision outcome.** Chosen option: `Pi:«model id»`, from `smith-ctx-pi/scripts/attribution-model-source.sh`, listed after the Claude Code source in `smith-style/scripts/attribution-model-sources.txt`. The pi guard gives its source `PI_MODEL` and `PI_PROVIDER` from `ctx.model` and asks that source alone, with `attribution.sh value --only`, so no Claude Code source runs for pi.

**Consequences.** In a session where no Claude Code model file exists and `PI_MODEL` is set, `attribution.sh` prints a `Pi:` value; the tests of `attribution.sh` clear `PI_MODEL` where they expect no source.
