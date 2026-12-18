import { classifyCall, loadTokenizer } from "../../smith-guidance/scripts/lib/external-write.mjs";
import { askCoordinator, workerDispatch } from "./lib/coordinator-ask.mjs";
import { deniedReason, previewText } from "../../smith-guidance/scripts/lib/write-preview.mjs";

const DIALOG_TITLE = "External write: confirm the payload";

function blocked(subject, cause) {
  return { block: true, reason: `External write '${subject}' was not run: ${cause}.` };
}

async function judge(event, ctx) {
  const call = { cwd: ctx.cwd, toolName: event.toolName, toolInput: event.input };
  const write = classifyCall(call, { tokenizer: await loadTokenizer() });
  if (!write) return undefined;
  if (write.denials) return { block: true, reason: deniedReason(write) };
  const dispatchId = await workerDispatch();
  if (dispatchId) {
    const reply = await askCoordinator({ dispatchId, name: "external-write-guard", reason: "An external write needs its payload confirmed.", payload: previewText(write, call) });
    return reply.approved ? undefined : blocked(write.subject, reply.cause);
  }
  if (!ctx.hasUI) return blocked(write.subject, "no dialog is available to ask the user");
  const confirmed = await ctx.ui.confirm(DIALOG_TITLE, previewText(write, call));
  return confirmed === true ? undefined : blocked(write.subject, "the user did not approve it");
}

export default function externalWriteGuard(pi) {
  pi.on("tool_call", async (event, ctx) => {
    try {
      return await judge(event, ctx);
    } catch {
      return blocked(event.toolName, "the guard failed while asking the user");
    }
  });
}
