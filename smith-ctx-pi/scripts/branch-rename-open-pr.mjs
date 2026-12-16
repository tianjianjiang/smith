import { judgeBranchRename } from "../../smith-git/scripts/lib/branch-rename.mjs";
import { bashCommand, guardExtension } from "./lib/guard.mjs";

function judge(event, ctx) {
  const command = bashCommand(event);
  return command === null ? null : judgeBranchRename(command, ctx.cwd);
}

export default guardExtension({ name: "branch-rename-open-pr", judge });
