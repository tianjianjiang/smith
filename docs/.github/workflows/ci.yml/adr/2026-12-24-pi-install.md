---
status: accepted
date: 2026-12-24
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-6", "Claude:claude-opus-5-6"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-24-pi-install — CI installs pi from a lock file of this repository

In the context of the loader checks, which load each pi extension with pi's own loader, facing a runner without pi, on which those checks were skipped, the decision, made by the owner on 2026-12-24, is a manifest and lock file in `.github/pi/` that pin `@earendil-works/pi-coding-agent` 1.11.0, installed with `npm ci --ignore-scripts`, and against the lock file of the pi release and against a global install, to achieve a pinned tree with an integrity hash per package, accepting more files and an install in every run of the job `check`.

**Context.** An extension that fails to load stops every normal start of pi ([`smith-ctx-pi/references/EXTENSIONS.md`](https://github.com/tianjianjiang/smith/blob/045fa881eac856cb2ddf07d78621e8ec4fc1bd38/smith-ctx-pi/references/EXTENSIONS.md?plain=1#L124)). The pi README states that pi needs no dependency lifecycle scripts for a normal npm installation and that the npm package does not pin transitive dependencies (https://github.com/earendil-works/pi/blob/968e93846beaa5c881d32ed95dd8b7be072e323f/README.md, retrieved 2026-12-24). pi 1.11.0 needs Node.js 22.19 or newer, and `ubuntu-latest` is Ubuntu 26.04 (https://github.com/actions/runner-images/blob/ea8eb22810637025d59b2196599f02f419b2e1d9/README.md), whose image provides Node.js 24.24.0 (https://github.com/actions/runner-images/blob/ea8eb22810637025d59b2196599f02f419b2e1d9/images/ubuntu/Ubuntu2604-Readme.md, both retrieved 2026-12-24). `actions.lock` covers `uses:` entries only.

**Decision drivers.** Pinned and hash-checked transitive dependencies; updates proposed by Dependabot; no dependency lifecycle script.

**Considered options.**

- An own manifest and lock file. Pro: every package has an integrity hash, and the manifest lets Dependabot raise a pull request for a new version (https://docs.github.com/en/code-security/dependabot/dependabot-version-updates/about-dependabot-version-updates, retrieved 2026-12-30). Con: two files to maintain in this repository.
- The release assets `pi-coding-agent-install-package.json` and `pi-coding-agent-install-package-lock.json` of pi (https://github.com/earendil-works/pi/releases/tag/v1.11.0, retrieved 2026-12-30). Pro: the tree that the installer of pi.dev installs, as the pi README states. Con: the `@earendil-works` entries of that lock file carry no integrity hash, and an update would rewrite the copy away from upstream.
- `npm install -g` of one version. Pro: one line. Con: transitive dependencies float, and Dependabot has no manifest to read.

**Decision outcome.** Chosen option: the own manifest and lock file. `dependabot.yml` gets an `npm` entry for `/.github/pi`, weekly, with the prefix `build`. `tools/test/helpers/pi-loader.sh` finds pi in a plain npm layout as well as in the managed install.

**Consequences.** A new pi version reaches CI through a Dependabot pull request. Known vulnerabilities in the dependencies of pi can appear as Dependabot alerts of this repository (https://docs.github.com/en/code-security/dependabot/dependabot-alerts/about-dependabot-alerts, retrieved 2026-12-30).
