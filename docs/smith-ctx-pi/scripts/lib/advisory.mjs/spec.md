# Spec: the frame of the pi advisories

> The why is in `intent.md`; the decision is in `adr/`. The code is
> `smith-ctx-pi/scripts/lib/advisory.mjs`; the tests are those of the advisory extensions.

## §append

**EARS**: When an advisory's judging returns a message, the frame shall return the result's content with one text block added after the original blocks, and shall leave `isError` and the details as they are.

**GWT**:
- Given a result with one text block `done`
- When the frame handles it with the message `note`
- Then the returned content holds `done` and `note` in that order, and nothing else of the result is returned.

## §silent

**EARS**: When judging returns nothing, the frame shall return nothing.

**GWT**:
- Given a call the advisory does not concern
- When the frame handles its result
- Then it returns undefined.

## §failure

**EARS**: When judging throws, the frame shall return nothing and, while `ctx.hasUI` is true, show `«name»: the advisory failed: «first line of the error»` at level `warning`.

**GWT**:
- Given a judging that throws `boom` followed by a second line
- When the frame handles a result with and without a UI
- Then nothing is returned, the notice holds only `boom` and is shown only with a UI.
