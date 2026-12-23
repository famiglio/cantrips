# create-herald-token

Gets a token of the `famiglio-herald` GitHub App from [Herald](https://github.com/famiglio/herald), for the repository of the run only. The job proves who it is with its GitHub OIDC token, so the private key of the app never leaves Herald, and the repository needs no secret.

The token can write the contents and the pull requests of that one repository, and lives one hour. Herald gives it only to a run on the default branch, in the `release` environment, after a `push`, a `schedule` or a `workflow_dispatch`, of an account that Herald allows.

## Use

The account must be allowed by Herald, and the app installed on the repository. The job needs `id-token: write`, and the `release` environment.

```yaml
jobs:
  version:
    name: Version packages
    runs-on: ubuntu-latest
    timeout-minutes: 15
    environment: release
    permissions:
      contents: read
      id-token: write

    steps:
      - name: Get a token from Herald
        id: herald
        uses: famiglio/cantrips/actions/create-herald-token@main
        with:
          url: https://herald-virid.vercel.app

      - name: Open or update the version pull request
        uses: famiglio/cantrips/actions/open-version-pr@main
        with:
          token: ${{ steps.herald.outputs.token }}
          title: 'chore(release): version packages'

      # A composite action has no cleanup of its own. Keep this step last.
      - name: Revoke the token
        if: always() && steps.herald.outputs.token != ''
        env:
          GH_TOKEN: ${{ steps.herald.outputs.token }}
        run: gh api --method DELETE /installation/token
```

Pin `@main` to a commit SHA: the token can write to the repository.

## Inputs

| Input | Required | What it does                                                                            |
| ----- | -------- | --------------------------------------------------------------------------------------- |
| `url` | Yes      | The https address of Herald, without a path. It is also the audience of the OIDC token. |

## Outputs

| Output       | What it is                                                                   |
| ------------ | ---------------------------------------------------------------------------- |
| `token`      | The token. The action masks it, and the OIDC token, before any other output. |
| `expires-at` | When the token expires, such as `2026-12-22T15:00:00Z`.                      |

## When it fails

The action stops with one error line:

- Without `id-token: write`, or in a pull request from a fork, GitHub gives no OIDC token.
- When Herald refuses, the line has the HTTP status, the reason and the trace ID, such as `Herald gave no token (HTTP 403, environment)`. The reasons are `account`, `event`, `environment`, `branch` and `not-installed`, among others. Give the trace ID to the people who run Herald.
