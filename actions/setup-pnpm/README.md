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

## Firewall

The action installs the dependencies through the free edition of [Socket Firewall](https://github.com/SocketDev/sfw-free), which blocks the packages that Socket knows as malware. It needs no token. When it blocks a package, the install fails, and the summary of the job names the package.

- It checks only what pnpm downloads. With the cache on, a package that is already in the pnpm store is not checked again.
- With `install: false`, it does nothing: an install in a later step does not go through the firewall.
- It asks Socket about each package. If Socket does not work and blocks your jobs, turn it off for a while:

```yaml
- uses: famiglio/cantrips/actions/setup-pnpm@main
  with:
    firewall: false
```

## Inputs

| Input      | Required | Default | What it does                                                       |
| ---------- | -------- | ------- | ------------------------------------------------------------------ |
| `cache`    | No       | `true`  | Restores and saves the pnpm store between runs.                    |
| `install`  | No       | `true`  | Installs the dependencies, with the lock file as it is.            |
| `firewall` | No       | `true`  | Installs them through Socket Firewall, which blocks known malware. |

Each input is `true` or `false`. The action fails with a clear message on another value.

## Files

The root of the repository needs `package.json` with `packageManager`, `.nvmrc`, and `pnpm-lock.yaml`.
