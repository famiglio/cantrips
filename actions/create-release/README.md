# create-release

Tags the version of the project, and creates its GitHub release.

Run it after each push to `main`. It does nothing, and does not fail, when:

- `.changeset/` still has changesets, which wait for the version pull request;
- the version is `0.0.0`;
- the version has a release already.

A version such as `2.0.0-alpha.1` becomes a prerelease. The tag points to the commit of the workflow run.

## Use

Check out the repository first: the action reads its files.

```yaml
jobs:
  release:
    name: Tag and release
    runs-on: ubuntu-latest
    timeout-minutes: 5
    permissions:
      contents: write # To create the tag and the release.
    # One release at a time, so two pushes cannot race to tag the same version.
    concurrency:
      group: ${{ github.workflow }}-release
      cancel-in-progress: false

    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false

      - uses: famiglio/cantrips/actions/create-release@main
        with:
          token: ${{ github.token }}
```

Pin `@main` to a commit SHA: this action gets a token that can write.

A tag created with `github.token` starts no other workflow. If the tag must start one, such as a publish to npm, use the token of a GitHub App.

## Inputs

| Input       | Required | Default                       | What it does                                                                                        |
| ----------- | -------- | ----------------------------- | --------------------------------------------------------------------------------------------------- |
| `token`     | Yes      |                               | Creates the tag and the release. It needs the contents write permission.                            |
| `version`   | No       | The version of `package.json` | The version to release, without the `v`. Set it when the root package has no version.               |
| `changelog` | No       |                               | The changelog to take the notes from, such as `CHANGELOG.md`. GitHub generates them if it is empty. |

With `changelog`, the notes are the text under the heading `## <version>`. The action fails if that part is missing or empty.

## Outputs

| Output    | What it is                                                                                |
| --------- | ----------------------------------------------------------------------------------------- |
| `created` | `true` if this run created the release, and `false` if there was nothing to release.      |
| `tag`     | The tag of the release that this run created, such as `v1.4.0`. Empty if it created none. |

## Test

`pnpm test` runs `create-release.test.sh`. It uses a fake `gh`, so it never creates a release. It needs [`jq`](https://jqlang.org/).
