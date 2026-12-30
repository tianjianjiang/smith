# Plan: add .github/dependabot.yml (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `.github/dependabot.yml`: one update block for `github-actions` and a second
  one for `npm` in `/.github/pi`.
- `docs/.github/dependabot.yml/`: these documents.

## Order of work

1. `docs(.github): add intent, spec, plan and ADRs for dependabot.yml`.
2. `ci: add Dependabot version updates for GitHub Actions`: the file, with the
   block for `github-actions`.
3. `ci: install pi so the loader checks run`: the block for `npm`. The plan of
   `ci.yml` covers the rest of that change.

## Risks

- The lockfile format is at `v0.0.3`. If Dependabot does not regenerate the
  entry, its pull request changes `ci.yml` alone and `gh actions-lock` has to
  be run on the branch. Proof 2 shows it.
- The documents do not say how Dependabot writes the word after the prefix. The
  first pull request shows it, and no key is added for it.
- If `smith-axiom-identifier/action.yml` gains a `uses`, the `directories`
  value for it has to be decided then.

## Proof

1. Before the merge. The file parses and has the keys the spec names.
   For the `github-actions` block the expected output is
   `[2, "github-actions", "/", "weekly", "build"]`.

   ```shell
   ruby -ryaml -e 'c = YAML.load_file(".github/dependabot.yml"); u = c["updates"][0]; p [c["version"], u["package-ecosystem"], u["directory"], u["schedule"]["interval"], u["commit-message"]["prefix"]]'
   ```

   For the `npm` block the expected output is
   `["npm", "/.github/pi", "weekly", "build"]`.

   ```shell
   ruby -ryaml -e 'u = YAML.load_file(".github/dependabot.yml")["updates"][1]; p [u["package-ecosystem"], u["directory"], u["schedule"]["interval"], u["commit-message"]["prefix"]]'
   ```

2. After the merge. Dependabot's pull requests, read with `gh`. Expected when an
   action has a newer release: a pull request titled `build: ...` from
   `dependabot[bot]` that lists both
   `.github/workflows/ci.yml` and `.github/workflows/actions.lock`, with the
   checks `check` and `action` succeeded, and a verified squash commit after
   its merge. Expected when pi has a newer version: a pull request titled
   `build: ...` from `dependabot[bot]` that lists `.github/pi/package.json` and
   `.github/pi/package-lock.json`, with the same checks succeeded.

   ```shell
   gh pr list --author 'app/dependabot' --state all --json number,title
   gh pr view «number» --json files,statusCheckRollup
   gh api repos/tianjianjiang/smith/commits/«merge commit» --jq .commit.verification.verified
   ```

   GitHub's guide states that after the file is checked in, "Dependabot checks
   for new versions of your actions." When no action has a newer release, no
   such pull request opens, and the check repeats a week later.

## Definition of done

Everything the repository requires of every change: `smith-dev` quality
gates, `smith-preflight` GO, and the `smith-review` receipt.
