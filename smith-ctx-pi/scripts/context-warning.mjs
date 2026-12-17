import { contextBand } from "../../smith-ctx/scripts/lib/context-warning.mjs";

const TEXT_BY_BAND = {
  "warning-compact": (percent) => `Context at ${percent}% (warning). Recommend: /compact to summarize context.`,
  "warning-compact-or-new": (percent) =>
    `Context at ${percent}% (warning). Recommend: /compact (summarize) or /new (fresh session).`,
  critical: (percent) => `Context at ${percent}% (critical). Checkpoint work, then start a new session with /new.`,
};

export default function contextWarning(pi) {
  let lastBand = "none";
  pi.on("before_agent_start", (event, ctx) => {
    try {
      if (event.messageType !== "user") return undefined;
      const percent = ctx.getContextUsage()?.percent;
      const band = contextBand(percent);
      const spoken = lastBand;
      lastBand = band;
      if (band === "none" || band === spoken) return undefined;
      const content = TEXT_BY_BAND[band](Math.floor(percent));
      return { message: { customType: "context-warning", content, display: true } };
    } catch (error) {
      if (ctx.hasUI) ctx.ui.notify(`context-warning: the advisory failed: ${String(error?.message ?? error).split("\n")[0]}`, "warning");
      return undefined;
    }
  });
}
