import { judgeAmend } from "../../smith-git/scripts/lib/amend-shared.mjs";
import { bashCommand, guardExtension } from "./lib/guard.mjs";

function judge(event, ctx) {
  const command = bashCommand(event);
  return command === null ? null : judgeAmend(command, ctx.cwd);
}

export default guardExtension({ name: "amend-shared-commit-guard", judge });
