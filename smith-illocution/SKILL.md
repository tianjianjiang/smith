---
name: smith-illocution
description: Stating progress and results in message text. Use when a run is asynchronous, in the background or an agent run, whose readers and status trackers see message text only.
---

# In-Band Progress

**Scope:** Progress and results of async, background and agent runs, stated
in message text

In async, background and agent runs, state progress and results in your
own message text: readers and status trackers never see tool output or a
subagent's return.

1. Narrate the approach before acting
2. End each turn with `result:`, `needs input:` or `failed:`; never go
   silent mid-task
3. Write large content to a file; show a summary and the path

## Related

- `@smith-subagents/SKILL.md` - Subagent spawning and returns
