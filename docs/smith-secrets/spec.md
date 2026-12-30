# Spec: a skill for credentials and personal data during agent work

Decisions: [2026-12-22-secrets-skill](adr/2026-12-22-secrets-skill.md),
[2026-12-23-secrets-skill-name](adr/2026-12-23-secrets-skill-name.md),
[2026-12-23-secrets-rule-scope](adr/2026-12-23-secrets-rule-scope.md),
[2026-12-30-public-signature](../smith-guidance/scripts/lib/personal-data.mjs/adr/2026-12-30-public-signature.md).
EARS is Easy Approach to Requirements Syntax. Each scenario is carried out
by the Proof commands of `plan.md`.

## Requirements

### SEC-1

The skill `smith-secrets` shall forbid printing a credential or the user's
personal data.

- Given `smith-secrets/SKILL.md`
- When its section "Hard Limits" is read
- Then a bullet forbids printing one in a reply, a command's output, a log
  or a test result.

### SEC-2

The skill shall forbid storing a credential or the user's personal data, and
shall say that the public signature, as defined in
`docs/smith-guidance/scripts/lib/personal-data.mjs/intent.md#public-signature-v0.1.0-sha256-c3e24d09f16b39fde18500f9c016436dfcc922082b9197dfc837955fb781cdfb`,
is not personal data and may be written to a file.

- Given `smith-secrets/SKILL.md`
- When its section "Hard Limits" is read
- Then a bullet forbids writing one into a file, note, memory, checkpoint,
  plan, commit or pull request, and says that the public signature is not
  personal data and may be written to a file.

### SEC-3

When an agent checks whether a credential or personal data is present, the
skill shall require a command whose output is a number, and shall forbid
displaying a match.

- Given `smith-secrets/SKILL.md`
- When its section "Detect by counting" is read
- Then it names a counting form (`--count-matches`) and says to show no
  match or line.

### SEC-4

The skill shall forbid writing a literal detection marker into a note or
memory, and shall give the reason.

- Given `smith-secrets/SKILL.md`
- When its section "Keep markers out of notes" is read
- Then it says to note the class of marker and its count and never the
  marker, and says a reader that filters markers drops the whole line.

### SEC-5

Where a store compresses its blocks, the skill shall point to
`smith-secrets/references/COMPRESSED-STORES.md`, which shall hold the
LevelDB and Snappy case as an example and not as a rule.

- Given `smith-secrets/SKILL.md` and the reference file
- When each is read
- Then the skill names the reference file, the reference file's first
  paragraph says it is an example and not a rule, and each fact about the
  LevelDB table format or the Snappy format carries a URL pinned to a
  commit of the project that defines it.

### SEC-6

The skill and its reference shall name no agent harness and shall restate
no text of `smith-guidance`, `smith-standards`, `smith-removal` or the
`personal-data-guard` reference, except what SEC-2 requires on the public
signature.

- Given `smith-secrets/SKILL.md` and `smith-secrets/references/`
- When searched for the names of the agent harnesses of this repository and
  for `protectedIdentifiers`, `Safety Rules` and `Trash`
- Then no file holds any of them.

### SEC-7

The skill shall state in its frontmatter `description` when to use it, shall
name a folder equal to its `name`, and shall not be always loaded.

- Given `smith-secrets/SKILL.md` and `AGENTS.md`
- When the frontmatter is read and `AGENTS.md` is searched for
  `smith-secrets`
- Then `name` is `smith-secrets`, `description` holds "Use when", and
  `AGENTS.md` does not hold the name.

### SEC-8

The repository shall list `smith-secrets` once in the skills table of
`README.md` and shall hold a trigger eval for it.

- Given `README.md` and `evals/smith-secrets/SKILL.md/skill-trigger.json`
- When each is searched for `smith-secrets`
- Then `README.md` holds it once in the table and the eval file holds the
  skill name, with both `should_trigger` and `should_not_trigger` lists.

### SEC-9

No file of the change shall hold a credential-shaped string or a literal
detection marker.

- Given the working tree and every commit of the branch
- When the secret scan of `smith-preflight` runs over them and the files are
  searched for the marker classes with a count-only command
- Then the scan finds nothing and each count is 0.
