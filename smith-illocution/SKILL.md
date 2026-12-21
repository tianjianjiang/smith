---
name: smith-illocution
description: Writing messages for a reader. Use when drafting a message for the user to send, reporting to the user, or reporting from an asynchronous, background or agent run whose readers see message text only.
---

# Messages for a Reader

**Scope:** Messages for a reader: drafts the user sends, reports to the user,
and updates from async, background and agent runs

## Every Message

- Be concise; omit what the reader knows or was already asked
- Ask each question once
- Plain words first; a citation supports them, never replaces them

## Async, Background and Agent Runs

In async, background and agent runs, state progress and results in your
own message text: readers and status trackers never see tool output or a
subagent's return.

1. Narrate the approach before acting
2. End each turn with `result:`, `needs input:` or `failed:`; never go
   silent mid-task
3. Write large content to a file; show a summary and the path

## Related

- `@smith-subagents/SKILL.md` - Subagent spawning and returns
