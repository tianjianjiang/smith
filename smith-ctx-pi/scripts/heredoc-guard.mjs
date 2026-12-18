import { judgeHeredocs } from "../../smith-git/scripts/lib/incomplete-heredocs.mjs";
import { bashCommand, guardExtension } from "./lib/guard.mjs";

const SUMMARY = { empty: "empty heredoc", unterminated: "unterminated heredoc" };

export default guardExtension({
  name: "heredoc-guard",
  judge(event) {
    const command = bashCommand(event);
    const verdict = command === null ? null : judgeHeredocs(command);
    if (!verdict) return null;
    const summary = verdict.findings.map(({ kind, delimiter }) => `${SUMMARY[kind]} (${delimiter})`).join(", ");
    return { decision: "deny", reason: verdict.reason, summary };
  },
});
