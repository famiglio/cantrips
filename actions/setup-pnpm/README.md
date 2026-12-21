# setup-pnpm

Sets up pnpm and Node.js in the versions of the project, and installs its dependencies.

The action reads the pnpm version from `packageManager` in `package.json`, and the Node.js version from `.nvmrc`. It then runs `pnpm install --frozen-lockfile`, which fails if `pnpm-lock.yaml` is out of date.

## Use

Check out the repository first: the action reads its files.

```yaml
steps:
  - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
    with:
      persist-credentials: false

  - uses: famiglio/cantrips/actions/setup-pnpm@main

  - run: pnpm lint
```

Pin `@main` to a commit SHA when the workflow handles secrets.

In a job that has secrets or publishes a package, turn the cache off, so that the job uses no file that another workflow has saved:

```yaml
- uses: famiglio/cantrips/actions/setup-pnpm@main
  with:
    cache: false
```

## Inputs

| Input     | Required | Default | What it does                                            |
| --------- | -------- | ------- | ------------------------------------------------------- |
| `cache`   | No       | `true`  | Restores and saves the pnpm store between runs.         |
| `install` | No       | `true`  | Installs the dependencies, with the lock file as it is. |

Each input is `true` or `false`. The action fails with a clear message on another value.

## Files

The root of the repository needs `package.json` with `packageManager`, `.nvmrc`, and `pnpm-lock.yaml`.
