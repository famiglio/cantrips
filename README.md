# cantrips

![famiglio/cantrips: a green and gold owl, next to the name cantrips and the words "Minor spells for your CI/CD pipelines."](assets/banner.png)

Minor spells for your CI/CD pipelines. Reusable GitHub Actions for the Famiglio ecosystem.

Each action lives in its own folder in `actions/`, and you can use it from any workflow of a Famiglio repository.

## Contents

- [Actions](#actions)
- [Use an action](#use-an-action)
- [Agent skills](#agent-skills)
- [Set up](#set-up)
- [License](#license)

## Actions

| Action                                                     | What it does                                                                               |
| ---------------------------------------------------------- | ------------------------------------------------------------------------------------------ |
| [`check-workflows`](actions/check-workflows)               | Finds mistakes and security problems in workflows and composite actions.                   |
| [`create-herald-token`](actions/create-herald-token)       | Gets a token of the famiglio-herald GitHub App from Herald, for the repository of the run. |
| [`create-release`](actions/create-release)                 | Tags the version of the project, and creates its GitHub release.                           |
| [`install-coderabbit-cli`](actions/install-coderabbit-cli) | Installs the CodeRabbit CLI, with signature and checksum verification.                     |
| [`open-version-pr`](actions/open-version-pr)               | Opens or updates the version pull request of Changesets.                                   |
| [`setup-pnpm`](actions/setup-pnpm)                         | Sets up pnpm and Node.js in the versions of the project, and installs its dependencies.    |

## Use an action

```yaml
steps:
  - uses: famiglio/cantrips/actions/<name>@main
    with:
      # The inputs of the action, in its README.
```

Pin `@main` to a commit SHA when the workflow handles secrets.

## Agent skills

Coding agents can learn to add these actions to a workflow with the [cantrips agent skills](skills/README.md):

```sh
npx skills add famiglio/cantrips
```

## Set up

1. Install Node.js in the version of `.nvmrc`, and [pnpm](https://pnpm.io/installation).
2. Run `pnpm install`.
3. Run `pnpm lint+fmt:check`, `pnpm lint:types`, `pnpm validate:configs` and `pnpm validate:skills`.

Read [CONTRIBUTING.md](CONTRIBUTING.md) for the details, and [AGENTS.md](AGENTS.md) for the instructions to AI agents.

## License

[MIT](LICENSE)
