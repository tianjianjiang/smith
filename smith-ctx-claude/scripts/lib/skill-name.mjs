import { realpathSync } from "node:fs";
import { basename } from "node:path";

// The plugin smith offers the folder smith-«name» as the skill smith:«name»
// (a link skills/«name» in the repository). A session names a skill by the
// call "smith:«name»" or by the base directory of its delivered text.
const PLUGIN = "smith";
const FOLDER_PREFIX = "smith-";

// The folder name that a Skill call stands for. A call of another plugin, or a
// bare name, stays as it is.
export function folderOfCall(call) {
  const name = call.toLowerCase();
  const colon = name.indexOf(":");
  if (colon === -1 || name.slice(0, colon) !== PLUGIN) return name;
  const rest = name.slice(colon + 1);
  return rest.startsWith(FOLDER_PREFIX) ? rest : `${FOLDER_PREFIX}${rest}`;
}

// The folder name of a base directory: the link `skills/ship` is read through
// to `smith-ship`; a folder that does not exist keeps its own last segment.
export function folderOfBaseDirectory(directory) {
  try {
    return basename(realpathSync(directory));
  } catch {
    return basename(directory);
  }
}

// The command names that start the skill in folder «folder», as typed or as
// recorded in a transcript.
export function commandNamesOfFolder(folder) {
  const names = [folder];
  if (folder.startsWith(FOLDER_PREFIX)) {
    names.push(`${PLUGIN}:${folder.slice(FOLDER_PREFIX.length)}`, `${PLUGIN}:${folder}`);
  }
  return names;
}
