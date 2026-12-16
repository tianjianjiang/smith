---
status: accepted
date: 2026-12-16
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-16-illocution-skill-name — The in-band progress rules live in a skill named smith-illocution

In the context of three rules on how an unattended run reports progress and results, facing a home that is neither context management nor specific to a harness, the decision is to move them with their words unchanged into a new skill named `smith-illocution`, and against `smith-ctx-claude`, against a skill named `smith-speech-act` and against keeping the reference file of `smith-guidance`, to achieve a skill that loads by its own description and whose name comes from an established ontology, accepting a new skill whose name a reader must look up once.

**Context.** The rules sit in `smith-guidance/references/IN-BAND-PROGRESS.md`. Their subject is an utterance whose purpose is to inform, request or report failure to a reader of message text. The concept is the speech act of LKIF Core, class `Speech_Act`, IRI `http://www.estrellaproject.org/lkif-core/expression.owl#Speech_Act`, whose comment defines it as "A speech act (or illocutionary act) creates some propositional attitude which qualifies an expression". FIPA SC00037J ([archived copy](https://web.archive.org/web/20240617075603/http://www.fipa.org/specs/fipa00037/SC00037J.html)) gives the acts the three markers correspond to: `inform` (§3.8), "The sender informs the receiver that a given proposition is true." for `result:`; `request` (§3.19), "The sender requests the receiver to perform some action." for `needs input:`; and `failure` (§3.7), "The action of telling another agent that an action was attempted but the attempt failed." for `failed:`.

**Decision drivers.** Names come from established ontologies; under `smith-skills/SKILL.md` a name reads general to specific, so a two-word name reads as a family and a member; agentskills.io names allow no underscore; the rules keep their words.

**Considered options.**

- `smith-illocution`, the one-word synonym in the LKIF definition. Pro: one word, no false family.
- `smith-speech-act`. Con: reads as family "speech", member "act".
- A member of the `smith-ctx` family. Con: the rules are not context management and name no harness.
- The reference file stays. Con: it does not load by a description of its own.

**Decision outcome.** Chosen option: the first. `smith-illocution/SKILL.md` holds the premise and the three rules as they stood in the reference file, which is removed in the same commit.

**Consequences.** `smith-subagents/SKILL.md` names the skill in place of the file. The body of the skill names neither LKIF nor FIPA; this record holds them.
