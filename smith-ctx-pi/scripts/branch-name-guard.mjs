import { judgeBranchName } from "../../smith-style/scripts/lib/branch-name.mjs";
import { bashCommand, guardExtension } from "./lib/guard.mjs";

function judge(event) {
  const command = bashCommand(event);
  return command === null ? null : judgeBranchName(command);
}

export default guardExtension({ name: "branch-name-guard", judge });
