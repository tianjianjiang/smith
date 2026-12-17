import { judgePostMerge } from "../../smith-git/scripts/lib/post-merge.mjs";
import { advisoryExtension } from "./lib/advisory.mjs";
import { bashCommand } from "./lib/guard.mjs";

function judge(event) {
  if (event.isError === true) return null;
  const command = bashCommand(event);
  return command === null ? null : judgePostMerge(command)?.message ?? null;
}

export default advisoryExtension({ name: "post-merge-pull-reminder", judge });
