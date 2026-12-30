---
name: smith-secrets
description: Credentials and personal data during agent work. Use when a task reads, searches, scans, copies or records a credential or personal data, and before writing a note, memory or checkpoint that could hold one.
---

# Secrets

**Scope:** Printing, storing and detecting a credential or personal data
**Prerequisites:** None (standalone)

## Hard Limits

- Never print a credential or the user's personal data, in a reply, an
  output, a log or a test result
- Never store one in a file, note, memory, checkpoint, plan, commit or pull
  request; record that it exists, not its value. The public signature, the
  user's git name with the GitHub no-reply address, is not personal data and
  may be written to a file

## Detect by counting

- Learn whether one is present from a count, such as
  `rg --count-matches «pattern» «path»`; show no match or line
- A count of 0 covers only what the command could read: decode a compressed
  store first (`references/COMPRESSED-STORES.md`)

## Keep markers out of notes

- Note the class of a detection marker and its count, never the marker: a
  reader that filters markers drops the whole line
