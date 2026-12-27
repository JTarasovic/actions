# actions

Composite actions and reusable workflows shared across JTarasovic's repos.

## Actions

| Action | What it does |
| --- | --- |
| [`download-verify-install`](download-verify-install/README.md) | Downloads a release asset, verifies its build-provenance attestation and SHA256, then installs it |
| [`pr-title`](pr-title/README.md) | Checks a pull request's title against Conventional Commits, for squash merges |

```yaml
- uses: JTarasovic/actions/download-verify-install@v1
- uses: JTarasovic/actions/pr-title@v1
```

## Reusable workflows

Each runs one job, with the least permissions it needs; the caller's `permissions` must grant at least those.

| Workflow | Job | Permissions | Inputs |
| --- | --- | --- | --- |
| `lint.yml`: [actionlint](https://github.com/kjanat/actionlint) (the kjanat fork, with shellcheck) and zizmor on the repo's workflows and actions | `lint` | `contents: read` | `actionlint-version`, `zizmor-version` |
| `secret-scan.yml`: betterleaks over the whole history | `betterleaks` | `contents: read` | `config` (default `.betterleaks.toml`, when it exists), `betterleaks-version` |
| `pre-commit.yml`: the repo's pre-commit hooks on every file, after its mise tools | `pre-commit` | `contents: read` | `skip` (pre-commit's `SKIP`), `mise-tools` (default: all) |
| `issue-inbox.yml`: labels a new issue that has no status label | `inbox` | `issues: write` | `label` (default `status:inbox`), `prefix` (default `status:`) |

```yaml
# .github/workflows/ci.yml
name: CI
"on":
  push:
    branches: [main]
  pull_request:

permissions:
  contents: read

jobs:
  lint:
    uses: JTarasovic/actions/.github/workflows/lint.yml@v1
  secrets:
    uses: JTarasovic/actions/.github/workflows/secret-scan.yml@v1
  pre-commit:
    uses: JTarasovic/actions/.github/workflows/pre-commit.yml@v1
    with:
      skip: some-local-only-hook
```

```yaml
# .github/workflows/issue-inbox.yml
name: Issue inbox
"on":
  issues:
    types: [opened, reopened]

permissions:
  issues: write

jobs:
  inbox:
    uses: JTarasovic/actions/.github/workflows/issue-inbox.yml@v1
```

- A required status check from a called workflow is named `<caller job> / <job>`: `secrets / betterleaks` above.
- The caller's `env` doesn't reach a called workflow: anything it needs is an input.

## Versions

- `vX.Y.Z` tags are fixed: a ruleset stops anyone moving or deleting them.
- `vX` follows the latest `vX.Y.Z`.
- Pin `@v1`, `@v1.2.3`, or a commit SHA with the version in a comment (`@<sha> # v1.2.3`), which Dependabot's `github-actions` updates keep current.
- Every action and workflow shares one version: a breaking change to any of them is a new major.

## Releasing

Changes land on `main` through a pull request: squash-merged once the code owner approves it and the check `ok` (lint, the secret scan, every test and the title) passes. `gh pr merge --auto --squash` queues it.

Every merge releases, once `ok` passes on `main` too. The pull request's title becomes the commit's, so it follows [Conventional Commits](https://www.conventionalcommits.org/), scoped to the action or workflow (`feat(secret-scan): …`): a breaking change bumps major, `feat` bumps minor, anything else patch.

## Local development

Tools are pinned with [mise](https://mise.jdx.dev/). The test tasks run download-verify-install's CI jobs with [act](https://github.com/nektos/act) (needs Docker) against the real GitHub API, with your `gh auth` token (or `GITHUB_TOKEN`).

```bash
mise install           # actionlint, zizmor, shellcheck, gh, act
mise run lint          # actionlint and zizmor, as lint.yml runs them
mise run test:success  # download-verify-install installs a real attested cli/cli release
mise run test:reject   # ... and rejects a bad checksum, a missing attestation, the wrong identity
mise run test:pr-title # pr-title takes and refuses the titles it should (no act)
mise run check         # lint + every test
```

`_ci.yml` is the repo's own CI; the `_` marks a workflow that isn't for callers. The Windows leg runs only on GitHub-hosted runners (act uses Linux containers).

## License

[MIT](LICENSE)
