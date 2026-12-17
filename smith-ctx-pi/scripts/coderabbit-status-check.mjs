import { judgeCoderabbitStatus } from "../../smith-gh-pr/scripts/lib/coderabbit-status.mjs";
import { advisoryExtension } from "./lib/advisory.mjs";
import { bashCommand } from "./lib/guard.mjs";

function judge(event) {
  if (event.isError === true) return null;
  const command = bashCommand(event);
  return command === null ? null : judgeCoderabbitStatus(command)?.message ?? null;
}

export default advisoryExtension({ name: "coderabbit-status-check", judge });
