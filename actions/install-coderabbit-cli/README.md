# install-coderabbit-cli

Installs the [CodeRabbit CLI](https://docs.coderabbit.ai/cli) and adds it to the `PATH` of the job.

The action downloads the release of the requested version, verifies the signature of `SHA256SUMS` with the pinned public key, checks the version and the checksums, and installs `coderabbit` in the install folder.

## Use

```yaml
steps:
  - uses: famiglio/cantrips/actions/install-coderabbit-cli@main
    with:
      version: 1.20261221.1

  - run: coderabbit --version
```

Pin `@main` to a commit SHA when the workflow handles secrets.

## Inputs

| Input         | Required | Default            | What it does                                  |
| ------------- | -------- | ------------------ | --------------------------------------------- |
| `version`     | No       | `1.20261221.1`     | The version of the CodeRabbit CLI to install. |
| `install-dir` | No       | `$HOME/.local/bin` | The folder to install the binary into.        |

## Outputs

| Output    | What it is                                    |
| --------- | --------------------------------------------- |
| `path`    | The absolute path of the `coderabbit` binary. |
| `version` | The installed version.                        |

## Platforms

Linux x86_64 only, for now. The action fails with a clear message on another platform.

## Version updates

Renovate updates the default `version` with the `custom.coderabbit-cli` datasource of `.github/renovate.json5`.
