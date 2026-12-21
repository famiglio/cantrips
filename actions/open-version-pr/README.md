# open-version-pr

Opens the version pull request of [Changesets](https://github.com/changesets/changesets), or updates the one that is open. It does nothing when `.changeset/` has no changesets.

It uses the token of a GitHub App, because a pull request opened with `github.token` starts no workflow, and its required checks would wait forever. The commit goes through the GitHub API, so it is signed.

It publishes nothing and creates no tag. After the merge, [create-release](../create-release) does that.

## Use

Install the GitHub App on the repository, with write access to the contents and the pull requests. The job also needs the files and the dependencies of the project.

```yaml
jobs:
  version:
    name: Version packages
    runs-on: ubuntu-latest
    timeout-minutes: 15
    # Has the private key of the GitHub App.
    environment: release
    # Two runs must not write the same branch.
    concurrency:
      group: ${{ github.workflow }}-version
      cancel-in-progress: false

    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false

      - uses: famiglio/cantrips/actions/setup-pnpm@main
        with:
          cache: false

      - uses: famiglio/cantrips/actions/open-version-pr@main
        with:
          client-id: ${{ vars.RELEASE_APP_CLIENT_ID }}
          private-key: ${{ secrets.RELEASE_APP_PRIVATE_KEY }}
          title: 'chore(release): version packages'
```

Pin `@main` to a commit SHA: these actions run in a job that has a private key.

## Inputs

| Input            | Required | Default             | What it does                                                          |
| ---------------- | -------- | ------------------- | --------------------------------------------------------------------- |
| `client-id`      | Yes      |                     | The client ID of the GitHub App.                                      |
| `private-key`    | Yes      |                     | The private key of the GitHub App.                                    |
| `title`          | Yes      |                     | The title of the pull request, and the message of its commit.         |
| `version-script` | No       | `pnpm bump:version` | Bumps the versions, writes the changelogs and removes the changesets. |

An action cannot read `vars` or `secrets`, so the workflow passes them. The action fails with a clear message when a required input is empty.

## Outputs

| Output           | What it is                                                                                      |
| ---------------- | ----------------------------------------------------------------------------------------------- |
| `has-changesets` | `true` if there were changesets, and `false` if there were none.                                |
| `number`         | The number of the pull request that was opened or updated. Empty when there were no changesets. |
