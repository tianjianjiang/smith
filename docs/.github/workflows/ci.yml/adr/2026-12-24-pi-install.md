---
status: accepted
date: 2026-12-24
authors: []
assisted-by: ["Claude:claude-sonnet-5-6"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-24-pi-install — CI installs pi from a lock file of this repository

In the context of the loader checks of the pi extensions, facing a runner without pi, on which those checks were skipped, the decision, made by the owner on 2026-12-24, is a manifest and lock file in `.github/pi/` that pin `@earendil-works/pi-coding-agent` 1.11.0, installed with `npm ci --ignore-scripts`, and against the lock file of the pi release and against a global install, to achieve a pinned tree with an integrity hash per package, accepting more files and an install in every run of the job `check`.

**Context.** An extension that fails to load stops every normal start of pi (`smith-ctx-pi/references/EXTENSIONS.md`). The pi README states that pi needs no dependency lifecycle scripts for a normal npm installation and that the npm package does not pin transitive dependencies (https://github.com/earendil-works/pi/blob/v1.11.0/README.md, retrieved 2026-12-24). pi 1.11.0 needs Node.js 22.19 or newer, and `ubuntu-latest` is Ubuntu 26.04 (https://github.com/actions/runner-images/blob/ea8eb22810637025d59b2196599f02f419b2e1d9/README.md), whose image provides Node.js 24.24.0 (https://github.com/actions/runner-images/blob/ea8eb22810637025d59b2196599f02f419b2e1d9/images/ubuntu/Ubuntu2604-Readme.md, both retrieved 2026-12-24). `actions.lock` covers `uses:` entries only.

**Decision drivers.** Pinned and hash-checked transitive dependencies; updates proposed by Dependabot; no dependency lifecycle script.

**Considered options.**

- An own manifest and lock file. Pro: every package has an integrity hash, and Dependabot updates both files. Con: the most new files.
- The `install-lock` assets of the pi release. Pro: the tree upstream tests. Con: its `@earendil-works` entries carry no integrity hash, and an update would rewrite the copy away from upstream.
- `npm install -g` of one version. Pro: one line. Con: transitive dependencies float, and Dependabot sees no pin.

**Decision outcome.** Chosen option: the own manifest and lock file. `dependabot.yml` gets an `npm` entry for `/.github/pi`, weekly, with the prefix `build`. `tools/test/helpers/pi-loader.sh` finds pi in a plain npm layout as well as in the managed install.

**Consequences.** A new pi version reaches CI through a Dependabot pull request. `npm audit` findings inside the dependencies of pi can appear as Dependabot alerts of this repository.
