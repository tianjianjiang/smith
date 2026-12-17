import { judgeStackCommand } from "../../smith-gh-pr/scripts/lib/gh-stack.mjs";
import { advisoryExtension } from "./lib/advisory.mjs";
import { bashCommand, guardExtension } from "./lib/guard.mjs";

function judge(event, ctx) {
  const command = bashCommand(event);
  if (command === null) return null;
  const verdict = judgeStackCommand(command, ctx.cwd);
  return verdict?.decision === "ask" ? verdict : null;
}

const registerGuard = guardExtension({ name: "gh-stack-guard", judge });

function suggest(event, ctx) {
  const command = bashCommand(event);
  if (command === null) return null;
  const verdict = judgeStackCommand(command, ctx.cwd);
  return verdict?.decision === "advise" ? verdict.message : null;
}

const registerSuggestion = advisoryExtension({ name: "gh-stack-guard", judge: suggest });

export default function ghStackGuard(pi) {
  registerGuard(pi);
  registerSuggestion(pi);
}
