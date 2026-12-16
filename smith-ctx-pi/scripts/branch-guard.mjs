import { isAbsolute, resolve } from "node:path";
import { judgeBranchEdit } from "../../smith-git/scripts/lib/branch-edit.mjs";
import { guardExtension } from "./lib/guard.mjs";

const EDIT_TOOLS = new Set(["edit", "write"]);
const REMEDY =
  "Create a dedicated branch or worktree BEFORE the first edit: " +
  "`git switch -c «type»/«description»`. Per the @smith-git branch-first rule.";

function judge(event, ctx) {
  if (!EDIT_TOOLS.has(event.toolName)) return null;
  const path = event.input?.path;
  if (typeof path !== "string" || path === "") return null;
  return judgeBranchEdit({
    file: isAbsolute(path) ? path : resolve(ctx.cwd, path),
    directory: "",
    remedy: REMEDY,
  });
}

export default guardExtension({ name: "branch-guard", judge });
