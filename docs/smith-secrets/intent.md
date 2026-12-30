# Intent: a skill for credentials and personal data during agent work

## Problem

No skill of this repository tells an agent how to handle a credential or the
user's personal data while it works. `smith-guidance/SKILL.md` (Safety Rules)
and `smith-standards/SKILL.md` hold no rule on either. The one guard that
touches personal data, `personal-data-guard`
(`smith-ctx-claude/references/HOOKS.md`), blocks a tool call whose input
spells out a string the user listed; it does not say what an agent does
with a credential, and it is a guard against carelessness that a skill-less
agent can still defeat by other routes.

Three failures follow from the gap:

- A credential is printed by a search or a dump, and so enters the
  transcript.
- A credential, or the exact text a scanner matches on, is written into a
  note or memory. A reader that filters such text then drops the whole line,
  and the note loses the sentence around it.
- A scan of a store that compresses its blocks reports no match, although
  the store holds one, because the scan read raw bytes only.

## Proposed outcome

- A small skill, `smith-secrets`, that is not always loaded and names no
  agent harness, holding three rules:
  - never print or store a credential;
  - detect one by counting matches, never by printing them;
  - keep literal detection markers out of notes and memories.
- A reference file of that skill with one worked example of scanning a
  compressed store, LevelDB table files with Snappy blocks. It is an
  example, not a rule, and each fact in it cites a primary source.
- A trigger eval, a row in the skills table of `README.md`, and no entry in
  `AGENTS.md`.

## Affected users and systems

- Agents that search, scan, copy or record anything that may hold a
  credential or personal data.
- `smith-secrets` (new), `evals/smith-secrets/`, `README.md`,
  `docs/smith-secrets/`.

## Constraints

- The skill restates nothing that `smith-guidance`, `smith-standards`,
  `smith-removal` or the `personal-data-guard` reference already holds.
- The skill is atomic and usable alone (`smith-skills/SKILL.md`, Critical
  Rules), and its description states when to use it.
- The repository is public: no credential-shaped text, and no literal
  detection marker, appears in the skill, its reference or these documents.
- The guard and its tests do not change in this package.

## Open questions

- Should the refusal text of `personal-data-guard` point to `smith-secrets`?
  It prints its `reason` from `smith-guidance/scripts/lib/personal-data.mjs`,
  and the pi adapter names its source in
  `smith-ctx-pi/scripts/personal-data-guard.mjs`. A pointer would reach an
  agent at the moment it has written a protected string. Proposal: yes, a
  one-clause pointer, in a later change that also edits the guard's tests;
  nothing changes here.

## Out of scope

- The durable evidence path (where a cited source is stored): another
  package, in `smith-checkpoint`.
- `smith-secret-guard-local`: a local, gitignored skill that covers commits
  to this repository only.
- Any change to `personal-data-guard`, its core, adapters or tests.
- A pointer to `smith-secrets` from `smith-preflight`, whose secret-scan
  gate tells the reader to scan "for credential-shaped content": a later
  change, after the skill exists at `origin/main`.
- Already present at `origin/main` and so not built again: a refusal never
  prints the matched string (`personal-data-guard` reference, "The refusal
  never prints the matched string"); no rule exists for credentials in
  `smith-guidance`, `smith-standards` or `smith-removal` (searched for
  secret, credential, token, password, sensitive, redact: no hit in the three
  files), so nothing of the new rules is duplicated.

## 2026-12-30: the skill names the public signature

The skill says that the public signature
(`docs/smith-guidance/scripts/lib/personal-data.mjs/intent.md#public-signature-v0.1.0-sha256-c3e24d09f16b39fde18500f9c016436dfcc922082b9197dfc837955fb781cdfb`)
is not personal data and may be written to a file. The
`personal-data-guard` reference says so too. This is the one exception to the
constraint that the skill restates nothing that the reference holds, because
an agent that reads only the skill would otherwise leave the signature out of
files.
