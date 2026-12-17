#!/usr/bin/env node
// branch-name-guard.mjs - PreToolUse hook (Conventional Branch naming enforcement)
//
// Enforces: @smith-style/SKILL.md Conventional Branch pattern
// Authoritative rule: @smith-style/SKILL.md lines 117-167
// Hooks: Bash (git commands + git push), EnterWorktree (warns, cannot block)
//
// Why both:
// - Bash git commands: blocks at creation time (git branch, checkout -b, switch -c)
// - Bash git push: blocks at push time (catches EnterWorktree-created branches)
// - EnterWorktree: warns to rename (cannot block - tool doesn't accept formatted names)
import { writeSync } from "node:fs";
import { readHookInput, blockWithError } from "../lib/hook-utils.mjs";
import { branchNameViolation, judgeBranchName } from "../../../smith-style/scripts/lib/branch-name.mjs";

function emitWarning(branchName, reason) {
  const typeMatch = branchName.match(/^worktree-(.+)$/);
  const baseName = typeMatch ? typeMatch[1] : branchName;

  const suggestion = `refactor/${baseName}`;
  const suggestionIsValid = !branchNameViolation(suggestion);

  writeSync(
    2,
    [
      `Warning: EnterWorktree will create branch '${branchName}' which ${reason}.`,
      suggestionIsValid
        ? `Rename immediately after: git branch -m ${suggestion}`
        : `Rename immediately after: git branch -m <type>/${baseName}`,
      "Per @smith-style/SKILL.md Branch Names",
      "(https://conventionalbranch.org/).",
    ].join(" ") + "\n",
  );
}

function main() {
  const input = readHookInput();
  if (!input || typeof input !== "object") return;

  if (input.tool_name === "Bash") {
    const verdict = judgeBranchName(input.tool_input && input.tool_input.command);
    if (verdict) blockWithError(verdict.reason);
  }

  if (input.tool_name === "EnterWorktree") {
    const name = input.tool_input && input.tool_input.name;
    if (!name) return;

    const branchName = `worktree-${name}`;
    const reason = branchNameViolation(branchName);
    if (reason) emitWarning(branchName, reason);
  }
}

main();
