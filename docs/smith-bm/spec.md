# Spec: Basic-Memory has its own skill

Decision: [2026-12-08-basic-memory-skill](adr/2026-12-08-basic-memory-skill.md).
EARS is Easy Approach to Requirements Syntax. Each scenario is carried out
by the Proof commands of `plan.md`.

## Requirements

### BM-1

The skill `smith-bm` shall state the install, tool, project and command
facts of Basic-Memory that `smith-checkpoint` and the checkpoint documents
used before.

- Given `smith-bm/SKILL.md`
- When it is read
- Then it has the sections Install, Tools, Project and Commands, and names
  `Can't locate revision`, `NOT_FOUND`, `BASIC_MEMORY_MCP_PROJECT`,
  `Project not found`, `bm project add`, `bm project move` and
  `bm reindex --full`.

### BM-2

Where `smith-bm/SKILL.md` locates Basic-Memory code, the locator shall be a
URL pinned to the commit of release 1.1.0 with an RFC 5147 line selector,
and shall carry no date.

- Given the links of `smith-bm/SKILL.md` into Basic-Memory
- When each is opened at its selector
- Then the lines hold the code the bullet describes (checked 2026-12-18
  against the installed 1.1.0, whose files equal the files of that commit),
  and every such URL holds the same 40-character commit.

### BM-3

`smith-checkpoint/SKILL.md` shall point to `smith-bm` and `smith-serena`
for the facts of a backend and shall not restate a fact that `smith-bm`
holds.

- Given `smith-checkpoint/SKILL.md`
- When it is searched for `Can't locate revision`, `uv tool install`,
  `typically gitignored` and `default_project`
- Then it holds none of them, and it names `@smith-bm/SKILL.md`.

### BM-4

`smith-bm/SKILL.md` shall name no agent harness.

- Given `smith-bm/SKILL.md`
- When it is searched for the names of the agent harnesses of this
  repository
- Then it holds none.

### BM-5

Where `smith-serena/SKILL.md` names Basic-Memory, it shall point to
`smith-bm`.

- Given the bullet of `smith-serena/SKILL.md` that names Basic-Memory
- When it is read
- Then it reads `` `@smith-bm/SKILL.md` `` and holds no description of the
  store.

### BM-6

The catalog of `smith-ctx-claude/REFERENCE.md`, the skills table of
`README.md` and `evals/smith-bm/SKILL.md/skill-trigger.json` shall name
`smith-bm`.

- Given those three files
- When each is searched for `smith-bm`
- Then each holds it.
