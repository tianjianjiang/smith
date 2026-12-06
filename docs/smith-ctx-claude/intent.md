# Intent: the Stop hook text says what the hook gives

## Problem

The context skill tells the agent that, when the Stop hook blocks, the hook
hands over the checkpoint label, the plan path and the body path. The block
message does not: it says to checkpoint the session and gives neither the
label nor the plan path. An agent that waits for them waits for nothing, or
invents them. One trigger-eval query for the checkpoint skill repeats the
same claim.

## Proposed outcome

- The skill says that the label and the plan path are chosen by the rules of
  the checkpoint skill, and that the stop block message gives neither.
- The skill keeps pointing to the one place that says what the hook does
  at each stop, and does not restate it.
- The eval query describes the situation without a hand-over of label and
  plan path, and still triggers the checkpoint skill.

## Affected users and systems

- Agents that read the context skill when the Stop hook blocks.
- The trigger eval of the checkpoint skill and its recorded runs.

## Constraints

- Only the stale lines change.
- Recorded eval results are history and are not edited.

## Open questions

None.

## Out of scope

- The recorded eval runs hold the prompt fingerprint of the old query. They
  stay, and no longer match the reworded query until the eval is run again.
- Other lines of the context skill (another change edits them).
