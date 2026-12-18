# Spec: the frame of the pi guards

> The why is in `intent.md`; the decision is in `adr/`. The code is
> `smith-ctx-pi/scripts/lib/guard.mjs`; the tests are the tests of the guards
> in `tests/smith-ctx-pi/scripts/`.

## §deny

**EARS**: When a guard's verdict is `deny`, the frame shall return `block` with
the verdict's reason, open no dialog, and, while `ctx.hasUI` is true, show one
`ctx.ui.notify` line `«guard» blocked: «summary»` at level `warning`.

**GWT**:
- Given a verdict `deny` with the summary `rename of 'feat/work', which has an open PR`
- When the handler runs with `hasUI` true
- Then it returns `block`, the notice reads `branch-rename-open-pr blocked: rename of 'feat/work', which has an open PR`, and no dialog opened.

## §ask

**EARS**: When a guard's verdict is `ask`, the session is not an Orca worker and
`ctx.hasUI` is true, the frame
shall show `ctx.ui.confirm` titled `«guard»: confirm` with the reason as its
message, let the call run on a yes, and otherwise return `block` with
`«guard»: the command was not run: the user did not approve it.`

**GWT**:
- Given a verdict `ask` and a dialog that answers no
- When the handler runs
- Then it returns `block` with that reason.

## §ask-without-ui

**EARS**: When a guard's verdict is `ask`, the session is not an Orca worker and
`ctx.hasUI` is false, the frame
shall return `block` with `«guard»: «reason» No dialog is available to ask the user, so the command was not run.`, and shall try no dialog.

**GWT**:
- Given a verdict `ask` and `hasUI` false
- When the handler runs
- Then it returns `block` and `confirm` was not called.

## §failure

**EARS**: When the guard or the dialog throws, the frame shall return `block`
with `«guard»: the guard failed, so this call was not checked and is blocked: «first line of the error»`.

**GWT**:
- Given a dialog that throws `dialog failed`
- When the handler runs
- Then it returns `block` with a reason that holds `the guard failed` and `dialog failed`.

## §advise

**EARS**: When a guard's verdict is `advise`, the frame shall let the call
run and, while `ctx.hasUI` is true, show the verdict's message once with
`ctx.ui.notify` at level `warning`; it shall not show the same message twice.

**GWT**:
- Given an `advise` verdict with the message `personal-data-guard: «path» could not be read ...` on two calls
- When the handler runs for both with `hasUI` true
- Then both run and the message was notified once; with `hasUI` false it was not notified.

## §judge-gets-pi

**EARS**: The frame shall give a guard's `judge` the `pi` object as its third
argument, so a guard can ask pi for its commands.

**GWT**:
- Given the skill-load-gate, which lists the skills through `pi.getCommands()`
- When the handler runs
- Then the guard reads the skill files from that list.

## §ask-worker (2026-12-18)

**EARS**: When a guard's verdict is `ask` and the session is an Orca worker,
the frame shall send the question to the coordinator as specified in
`lib/coordinator-ask.mjs/spec.md`, open no dialog, let the call run only on
`approve once`, and otherwise return `block` with
`«guard»: the call was not run: «cause».`

**GWT**:
- Given a verdict `ask`, a worker session with a UI, and the answer `decline`
- When the handler runs
- Then it returns `block` with `«guard»: the call was not run: the coordinator did not approve it.` and no dialog opened.
