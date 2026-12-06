import { mkdtempSync, renameSync } from "node:fs";
import { tmpdir } from "node:os";
import { basename, dirname, join, resolve } from "node:path";

const FOLDER_PREFIX = "smith-moved-aside-";

// A rename cannot cross devices (EXDEV). The temporary folder may sit on another device than the
// path, so a second try puts the fresh folder beside the path, which is on its device.
export function moveAside(path, rename = renameSync) {
  for (const parent of [tmpdir(), dirname(resolve(path))]) {
    const destination = join(mkdtempSync(join(parent, FOLDER_PREFIX)), basename(path));
    try {
      rename(path, destination);
      return destination;
    } catch (error) {
      if (error.code === "ENOENT") return undefined;
      if (error.code !== "EXDEV") throw error;
    }
  }
  throw Object.assign(new Error(`cannot move ${path} aside: no folder on its device took it`), { code: "EXDEV" });
}
