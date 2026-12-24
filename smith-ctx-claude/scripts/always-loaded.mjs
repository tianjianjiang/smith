#!/usr/bin/env node
import { readFileSync } from "node:fs";
import { alwaysLoadedText } from "../../smith-ctx/scripts/lib/always-loaded.mjs";

try {
  const { hook_event_name: hookEventName } = JSON.parse(readFileSync(0, "utf8"));
  const additionalContext = alwaysLoadedText(process.argv[2]);
  process.stdout.write(`${JSON.stringify({ hookSpecificOutput: { hookEventName, additionalContext } })}\n`);
} catch (error) {
  process.stderr.write(`always-loaded: ${error.message}\n`);
  process.exitCode = 1;
}
