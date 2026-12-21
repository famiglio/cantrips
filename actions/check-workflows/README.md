# check-workflows

Finds mistakes and security problems in the GitHub Actions files of the repository. It has no inputs and no outputs, and fails if a tool finds a problem.

| Tool                                              | What it checks                                                                                      |
| ------------------------------------------------- | --------------------------------------------------------------------------------------------------- |
| [actionlint](https://github.com/rhysd/actionlint) | The syntax, the expressions and the shell code of the workflows                                     |
| [zizmor](https://docs.zizmor.sh/)                 | The security of the workflows and of each `action.yml`, such as unpinned actions and code injection |

## Use

Check out the repository first: the action reads its files.

```yaml
jobs:
  workflows:
    name: Workflows
    runs-on: ubuntu-latest
    timeout-minutes: 10
    permissions:
      contents: read

    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false

      - uses: famiglio/cantrips/actions/check-workflows@main
```

Pin `@main` to a commit SHA: zizmor reports an action that is not pinned, this one included.

## Configure the tools

Each tool reads its own configuration from the repository: `.github/actionlint.yml` and `.github/zizmor.yml`. Neither is required.

actionlint 1.7.12 does not know the `$/` syntax for an action of the same repository, which zizmor asks for. A repository that has its own actions needs the `ignore` rule of [`.github/actionlint.yml`](../../.github/actionlint.yml).

## Platforms

Linux only: actionlint runs in a Docker container.
