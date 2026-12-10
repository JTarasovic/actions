# pr-title

Checks a pull request's title against [Conventional Commits](https://www.conventionalcommits.org/), for a repo that squash-merges with the title as the commit's subject: `type(scope)!: summary`.

- The type is one of `types`.
- The scope is optional. When `scopes` lists any, it must be one of them.
- The summary doesn't end with a full stop. With `lowercase`, it doesn't start with a capitalized word: `add`, not `Add`, though `README` is fine.

Every problem is reported as an error on the run.

```yaml
# .github/workflows/pr-title.yml
name: PR title
"on":
  pull_request:
    # edited: a fixed title is checked again, without a push
    types: [opened, edited, reopened, synchronize]

permissions: {}

jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: JTarasovic/actions/pr-title@v1
        with:
          scopes: services ui release deps
```

It needs no checkout and no token. Dependabot follows a repo's Conventional Commits with a `deps` scope (`chore(deps): …`), so a `scopes` list needs `deps`; or set `commit-message.prefix` in `dependabot.yml`.

## Inputs

| Input | Default | |
| --- | --- | --- |
| `types` | `build chore ci docs feat fix perf refactor revert style test` | Space-separated |
| `scopes` | empty: any scope, or none | Space-separated |
| `lowercase` | `true` | The summary mustn't start with a capitalized word |
| `title` | the pull request's | For testing, or another event |

## Tests

`test.sh` runs `check.sh` on titles it must take and titles it must refuse: `bash pr-title/test.sh`, or `mise run test:pr-title`.
