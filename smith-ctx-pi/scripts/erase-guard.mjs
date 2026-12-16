import { judgeErasure } from "../../smith-removal/scripts/lib/erasing-commands.mjs";

const BASH_TOOL = "bash";

function judge(event, ctx) {
  if (event.toolName !== BASH_TOOL) return undefined;
  const verdict = judgeErasure(event.input?.command);
  if (!verdict) return undefined;
  if (ctx.hasUI) ctx.ui.notify(`erase-guard blocked: ${verdict.erasures.join(", ")}`, "warning");
  return { block: true, reason: verdict.reason };
}

function failed(error) {
  const firstLine = String(error?.message ?? error).split("\n")[0];
  return { block: true, reason: `erase-guard: the guard failed, so this call was not checked and is blocked: ${firstLine}` };
}

export default function eraseGuard(pi) {
  pi.on("tool_call", async (event, ctx) => {
    try {
      return judge(event, ctx);
    } catch (error) {
      return failed(error);
    }
  });
}
