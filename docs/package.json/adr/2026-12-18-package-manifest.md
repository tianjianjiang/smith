---
status: superseded
date: 2026-12-18
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: ["2026-12-22-skills-in-package"]
---

# 2026-12-18-package-manifest — The pi extensions register through the repository as a pi package with one pattern

In the context of registering the twenty pi extensions of `smith-ctx-pi/scripts/`, facing a hand-kept list of absolute paths in the user's pi settings that cannot show a retired file, the decision is for the repository installed once as a local pi package whose `package.json` names the extensions by one pattern, and against keeping the list in the settings and against one entry file that imports the extensions, to achieve registration that follows the files in the folder, accepting that pi loads the package from the primary checkout and stores its path.

**Context.** pi installs a package from a local path, an npm name or a git source, and loads a local one in place; the `pi` key of its `package.json` names resources, and an entry may be a glob (https://github.com/earendil-works/pi/blob/v1.10.0/packages/coding-agent/docs/packages.md; the expansion is `expandPackageGlob` in https://github.com/earendil-works/pi/blob/v1.10.0/packages/coding-agent/src/core/package-manager.ts). A file that a manifest glob matches is loaded whatever its suffix, while pi's own folder discovery takes only `.ts` and `.js`. A path named in the settings that does not exist is skipped without a message (the same file, `collectFilesFromPaths`). Each extension imports sibling skill folders by relative path (`smith-ctx-pi/scripts/erase-guard.mjs`), so a package must hold the whole repository. `pi install «checkout»` into a scratch agent folder stored one `packages` entry, and pi's loader then loaded the twenty extensions once each without error (pi 1.10.0).

**Decision drivers.** Each extension is one independent file; no file lists the extensions or imports one for another; a retired file leaves nothing behind; pi reads nothing of Claude Code; the extensions load from the checkout they import from.

**Considered options.**

- One pattern in a root `package.json`, the repository installed as a package. Pro: a new or retired file needs no edit, and the pattern couples no extension to another. Con: a root `package.json` file, and the install stores the checkout's path.
- The twenty absolute paths in the settings, as before. Pro: no new file. Con: each change is a hand edit, and a retired path stays unseen.
- One entry file that imports every extension. Pro: one path in the settings. Con: it lists every extension and couples them, and each file would no longer load alone.
- A package from npm or a pinned git source. Pro: no checkout path. Con: the extensions would load from a copy that must be updated and tagged for every change.

**Decision outcome.** Chosen option: the root `package.json` with `name`, `private` and `pi.extensions` equal to `["smith-ctx-pi/scripts/*.mjs"]`, and nothing else; a test keeps the pattern equal to the files of the folder and has pi's loader load each once.

**Consequences.** A new extension is loaded in pi once the primary checkout holds its merge, which keeps the rule that registration follows the merge. A person runs `pi install «checkout»` once and removes the twenty settings entries. pi loads a file named by path and by package once (checked on 1.10.0), so a leftover entry does no harm, but a retired file would stay named there unseen. The package is local, so moving the checkout needs the install again. A future pi that changes manifest patterns would supersede this record.
