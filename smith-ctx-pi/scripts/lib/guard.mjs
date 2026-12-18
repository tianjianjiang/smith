import { askCoordinator, workerDispatch } from "./coordinator-ask.mjs";

function firstLine(error) {
  return String(error?.message ?? error).split("\n")[0];
}

function blocked(reason) {
  return { block: true, reason };
}

const advised = new Set();

async function answer(name, verdict, ctx, event) {
  if (verdict.decision === "advise") {
    if (ctx.hasUI && !advised.has(verdict.message)) {
      advised.add(verdict.message);
      ctx.ui.notify(verdict.message, "warning");
    }
    return undefined;
  }
  if (verdict.decision === "deny") {
    if (ctx.hasUI) ctx.ui.notify(`${name} blocked: ${verdict.summary}`, "warning");
    return blocked(verdict.reason);
  }
  const dispatchId = await workerDispatch();
  if (dispatchId) {
    const payload = JSON.stringify({ toolName: event.toolName, input: event.input });
    const reply = await askCoordinator({ dispatchId, name, reason: verdict.reason, payload });
    return reply.approved ? undefined : blocked(`${name}: the call was not run: ${reply.cause}.`);
  }
  if (!ctx.hasUI) return blocked(`${name}: ${verdict.reason} No dialog is available to ask the user, so the command was not run.`);
  const confirmed = await ctx.ui.confirm(`${name}: confirm`, verdict.reason);
  return confirmed === true ? undefined : blocked(`${name}: the command was not run: the user did not approve it.`);
}

// A pi extension for one guard. `judge(event, ctx, pi)` returns null to let the
// call run, { decision: "deny", reason, summary } to block it, or
// { decision: "ask", reason } to put it to the user in a dialog (or, in an
// Orca worker's session, to the worker's coordinator), or
// { decision: "advise", message } to let it run and tell the user once while a
// UI exists. An error in
// `judge` or in the dialog blocks the call, naming the guard and the first
// line of the error.
export function guardExtension({ name, judge }) {
  return function register(pi) {
    pi.on("tool_call", async (event, ctx) => {
      try {
        const verdict = await judge(event, ctx, pi);
        return verdict ? await answer(name, verdict, ctx, event) : undefined;
      } catch (error) {
        return blocked(`${name}: the guard failed, so this call was not checked and is blocked: ${firstLine(error)}`);
      }
    });
  };
}

export function bashCommand(event) {
  return event.toolName === "bash" && typeof event.input?.command === "string" ? event.input.command : null;
}
