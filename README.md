# cantrips

Minor spells for your CI/CD pipelines. Reusable GitHub Actions for the Famiglio ecosystem.

Each action lives in its own folder in `actions/`, and you can use it from any workflow of a Famiglio repository.

## Actions

The first action arrives in [#4](https://github.com/famiglio/cantrips/issues/4). The table below lists them as they are added.

| Action                                                     | What it does                                                           |
| ---------------------------------------------------------- | ---------------------------------------------------------------------- |
| [`install-coderabbit-cli`](actions/install-coderabbit-cli) | Installs the CodeRabbit CLI, with signature and checksum verification. |

## Use an action

```yaml
steps:
  - uses: famiglio/cantrips/actions/<name>@main
    with:
      # The inputs of the action, in its README.
```

Pin `@main` to a commit SHA when the workflow handles secrets.

## Set up

1. Install Node.js in the version of `.nvmrc`, and [pnpm](https://pnpm.io/installation).
2. Run `pnpm install`.
3. Run `pnpm lint+fmt:check`, `pnpm lint:types`, `pnpm validate:configs` and `pnpm validate:skills`.

Read [CONTRIBUTING.md](CONTRIBUTING.md) for the details, and [AGENTS.md](AGENTS.md) for the instructions to AI agents.

## License

[MIT](LICENSE)
