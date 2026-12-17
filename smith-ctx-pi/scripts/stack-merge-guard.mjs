import { judgeStackMerge } from "../../smith-gh-pr/scripts/lib/stack-merge.mjs";
import { bashCommand, guardExtension } from "./lib/guard.mjs";

function judge(event, ctx) {
  const command = bashCommand(event);
  return command === null ? null : judgeStackMerge(command, ctx.cwd);
}

export default guardExtension({ name: "stack-merge-guard", judge });
