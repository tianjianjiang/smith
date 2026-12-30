---
status: accepted
date: 2026-12-30
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-opus-5-6"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-30-public-signature — The public signature is not personal data and may be written to a file

In the context of the personal-data guard, facing decision records that must name their authors as git writes them and a guard that blocks calls that spell them, the decision is that the public signature (`docs/smith-guidance/scripts/lib/personal-data.mjs/intent.md#public-signature-v0.1.0-sha256-c3e24d09f16b39fde18500f9c016436dfcc922082b9197dfc837955fb781cdfb`) is not personal data and that the core leaves it out of its judgment in the text that a file-write tool writes, and against an exception for one line in one folder, to achieve one rule that fits every use of the signature in a file, accepting that an agent can write it to any file.

**Context.** The conventions for decision records ask for each author as git writes one (https://github.com/tianjianjiang/smith/blob/3f90be102c61a4aa6d97c533d261a27b7cd6dad3/docs/smith-axiom-identifier/adr/README.md#L16-L17). An agent under this guard cannot spell out the signature. GitHub documents its no-reply address as a commit address: "Set an email address in Git. You can use your GitHub-provided noreply email address or any email address." (https://docs.github.com/en/account-and-profile/how-tos/email-preferences/setting-your-commit-email-address, retrieved 2026-12-30). In an open source project the signature is public by design.

**Decision drivers.** A record names its authors. One definition serves every text that speaks of the signature. Nothing leaves the machine that did not before. The core names no harness.

**Considered options.**

- The signature in the text that a file-write tool writes, in any file. Pro: one rule, and no path to judge. Con: the guard does not see where the file goes later.
- The authors line of a decision record only, recognized by its path. Con: the rule describes a place and not the signature, every other use needs its own exception, and the path that the guard reads can differ from the file that is written.
- The signature in every tool call. Con: it would pass in a request to an outside service, which is what the guard was made to stop.
- An allowlist in the configuration file. Con: an entry would pass in every call, and each profile has to keep it.
- A script that fills the authors line from git. Con: one more step to remember, and an agent that later writes the whole record is blocked again.
- Leaving `authors: []`. Con: the record does not name its authors.

**Decision outcome.** Chosen option: the first. The signature counts only as a whole, so the name alone and the address alone are judged as before. The old text of an edit is not written text, so a signature there is still blocked, and an edit beside a signature must leave it out of its old text. The list `protectedIdentifiers` needs no change: a listed string that is part of the signature is left out with it, and a longer listed string that only overlaps it is still looked for in the whole call.

**Consequences.** The refusal says what the signature is and where it may stand. A person with any other address in force has no public signature: their calls are judged as before, and only the text of the refusal changes. `smith-secrets/SKILL.md` has to say the same. Who may add a `Signed-off-by:` trailer is not decided here.
