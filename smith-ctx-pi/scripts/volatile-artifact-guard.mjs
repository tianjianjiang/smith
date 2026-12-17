import {
  collectVolatileWrite,
  volatileMessage,
  volatilePrefixes,
} from "../../smith-removal/scripts/lib/volatile-paths.mjs";
import { toolCallsOf } from "./lib/branch-text.mjs";

const LABELS = "/tmp, ~/Downloads";
const CLOSING = " before you stop.";

export default function volatileArtifactGuard(pi) {
  const said = new Set();
  pi.on("agent_before_settle", (_event, ctx) => {
    try {
      const prefixes = volatilePrefixes();
      const found = new Set();
      for (const call of toolCallsOf(ctx.sessionManager.getBranch())) {
        if (call.name === "write" || call.name === "edit") collectVolatileWrite({ file: call.arguments.path }, prefixes, found);
        else if (call.name === "bash") collectVolatileWrite({ command: call.arguments.command }, prefixes, found);
      }
      if (found.size === 0) return undefined;
      const message = volatileMessage(found, LABELS, CLOSING);
      if (said.has(message)) return undefined;
      said.add(message);
      if (ctx.hasUI) ctx.ui.notify(message, "warning");
      return undefined;
    } catch (error) {
      if (ctx.hasUI) ctx.ui.notify(`volatile-artifact-guard: the advisory failed: ${String(error?.message ?? error).split("\n")[0]}`, "warning");
      return undefined;
    }
  });
}
