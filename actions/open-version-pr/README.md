# open-version-pr

Opens the version pull request of [Changesets](https://github.com/changesets/changesets), or updates the one that is open. It does nothing when `.changeset/` has no changesets.

It uses the token of a GitHub App, because a pull request opened with `github.token` starts no workflow, and its required checks would wait forever. Give it a token from [create-herald-token](../create-herald-token), or the client ID and the private key of your own app. The commit goes through the GitHub API, so it is signed.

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

With [create-herald-token](../create-herald-token), the repository needs no private key. Pass `token` instead of `client-id` and `private-key`:

```yaml
- name: Get a token from Herald
  id: herald
  uses: famiglio/cantrips/actions/create-herald-token@main
  with:
    url: https://herald-virid.vercel.app

- uses: famiglio/cantrips/actions/open-version-pr@main
  with:
    token: ${{ steps.herald.outputs.token }}
    title: 'chore(release): version packages'
```

The README of create-herald-token has the whole job, with the permissions and the last step that revokes the token.

## Inputs

| Input            | Required | Default             | What it does                                                          |
| ---------------- | -------- | ------------------- | --------------------------------------------------------------------- |
| `token`          | No       |                     | A token, such as the output of create-herald-token.                   |
| `client-id`      | No       |                     | The client ID of the GitHub App.                                      |
| `private-key`    | No       |                     | The private key of the GitHub App.                                    |
| `title`          | Yes      |                     | The title of the pull request, and the message of its commit.         |
| `version-script` | No       | `pnpm bump:version` | Bumps the versions, writes the changelogs and removes the changesets. |

Give `token`, or both `client-id` and `private-key`. The action fails with a clear message when none is given, when both are, or when only half of the app pair is there, and when `title` is empty. An action cannot read `vars` or `secrets`, so the workflow passes them.

## Outputs

| Output           | What it is                                                                                      |
| ---------------- | ----------------------------------------------------------------------------------------------- |
| `has-changesets` | `true` if there were changesets, and `false` if there were none.                                |
| `number`         | The number of the pull request that was opened or updated. Empty when there were no changesets. |
