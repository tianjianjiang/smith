import { homedir } from "node:os";
import { judgePersonalData } from "../../smith-guidance/scripts/lib/personal-data.mjs";
import { guardExtension } from "./lib/guard.mjs";

const CONFIG_VARIABLE = "SMITH_PERSONAL_DATA_GUARD_CONFIG";
const SOURCE_NOTE = "Source: smith-ctx-pi/references/EXTENSIONS.md, personal-data-guard.";
const WRITTEN_TEXT_KEY_BY_TOOL = { write: "content", edit: "newText" };
const UNSET_NOTE =
  `personal-data-guard: ${CONFIG_VARIABLE} is not set, so only git's user.email and user.name are protected.`;

function configPath() {
  return process.env[CONFIG_VARIABLE] || null;
}

function judge(event, ctx) {
  if (!("input" in event)) return null;
  return judgePersonalData({
    toolInput: event.input,
    writtenTextKey: WRITTEN_TEXT_KEY_BY_TOOL[event.toolName],
    directory: ctx.cwd,
    configPath: configPath(),
    homeDirectory: homedir(),
    sourceNote: SOURCE_NOTE,
  });
}

const registerGuard = guardExtension({ name: "personal-data-guard", judge });

export default function personalDataGuard(pi) {
  registerGuard(pi);
  pi.on("session_start", (_event, ctx) => {
    if (ctx.hasUI && !configPath()) ctx.ui.notify(UNSET_NOTE, "warning");
  });
}
