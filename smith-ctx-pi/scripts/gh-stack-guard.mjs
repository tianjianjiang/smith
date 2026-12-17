import { judgeStackCommand } from "../../smith-gh-pr/scripts/lib/gh-stack.mjs";
import { bashCommand, guardExtension } from "./lib/guard.mjs";

function judge(event, ctx) {
  const command = bashCommand(event);
  if (command === null) return null;
  const verdict = judgeStackCommand(command, ctx.cwd);
  return verdict?.decision === "ask" ? verdict : null;
}

export default guardExtension({ name: "gh-stack-guard", judge });
