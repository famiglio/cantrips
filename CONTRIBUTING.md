# Contribute to cantrips

Thank you for your help. The [Famiglio contributing guide](https://github.com/famiglio/.github/blob/main/CONTRIBUTING.md) explains how we work with issues, commits and pull requests, and our [Code of Conduct](https://github.com/famiglio/.github/blob/main/CODE_OF_CONDUCT.md) applies here too. This page says what is different in this repository.

Do not report a vulnerability in a public issue. Follow the [security policy](SECURITY.md).

## Set up

1. Install Git, Node.js in the version of `.nvmrc`, and [pnpm](https://pnpm.io/installation).
2. Fork the repository, clone your fork, and open its folder.
3. Run `pnpm install`. It also installs the Git hooks, and adds the [shared Git configuration](https://github.com/famiglio/spellbook/tree/main/packages/git-config) to this clone only.
4. Run `pnpm lint+fmt:check` and `pnpm lint:types`. They end without errors.

## Scripts

| Script                | What it does                                                                             | Changes files |
| --------------------- | ---------------------------------------------------------------------------------------- | ------------- |
| `lint`                | Checks the files with ESLint                                                             | No            |
| `lint:fix`            | Fixes what ESLint can fix                                                                | Yes           |
| `lint:types`          | Checks the types in the configuration files and in `scripts/`                            | No            |
| `lint:commit`         | Checks the messages of the commits that are not on `origin/main`                         | No            |
| `fmt`                 | Checks the format with Prettier                                                          | No            |
| `fmt:fix`             | Formats the files                                                                        | Yes           |
| `lint+fmt:check`      | Runs `lint` and `fmt`                                                                    | No            |
| `lint+fmt:fix`        | Runs `lint:fix` and `fmt:fix`                                                            | Yes           |
| `test`                | Tests the scripts of the actions. It needs [`jq`](https://jqlang.org/)                   | No            |
| `validate:configs`    | Checks the configuration of Lefthook and Renovate. It downloads Renovate, which is large | No            |
| `validate:skills`     | Checks the agent skills against the Agent Skills specification                           | No            |
| `note:change`         | Asks what changed, and writes a changeset                                                | Yes           |
| `bump:version`        | Bumps the version and the changelog from the changesets, then formats them               | Yes           |
| `sync:fix:config:git` | Adds the shared Git configuration to this clone. `pnpm install` runs it                  | Yes           |
| `commit`              | Asks questions, and writes the commit message                                            | No            |

There is no build and no spelling check, so those commands of the Famiglio guide do not exist here.

## Git hooks

- Before a commit, ESLint and Prettier fix the staged files.
- Commitlint then checks the commit message.
- After a pull, a merge or a change of branch, pnpm installs the dependencies again if the lock file changed.

## Checks on GitHub

Each pull request runs these checks, most of them with the same scripts as your computer:

| Check               | What it runs                                                                                                                                  |
| ------------------- | --------------------------------------------------------------------------------------------------------------------------------------------- |
| Code quality        | `lint`, `lint:types` and `fmt`                                                                                                                |
| Configs             | `validate:config:lefthook` and `validate:config:renovate`                                                                                     |
| PR title            | Commitlint on the title, and `lint:commit`                                                                                                    |
| Workflows           | actionlint and zizmor, with the `check-workflows` action. No script runs them                                                                 |
| Skill security      | Snyk Agent Scan on each `SKILL.md`, which it sends to Snyk. It is not required, and does not run on the pull requests of forks and Dependabot |
| Dependency security | Socket Firewall Free, which refuses malicious npm packages while pnpm downloads the dependencies. It is not required                          |

The rules in `.github/rulesets/protect-default-branch.json` require the first four checks, and allow only a squash merge. The rules in `.github/rulesets/protect-version-tags.json` block moving or deleting a `v*` tag. To change a rule, change the file in a pull request first. An administrator then applies it on GitHub.

## Release

The `release-packages.yml` workflow versions and releases the repository:

1. Add a changeset to your pull request with `pnpm note:change`, and choose the bump: patch for a fix, minor for a new action or option, major for a breaking change.
2. After the merge, the workflow opens a version pull request that bumps `package.json` and writes `CHANGELOG.md`.
3. A person reads the changelog and merges it. The workflow then creates the `v<version>` tag and the GitHub release.

Both jobs run in the `release` environment, and get a token of the famiglio-herald GitHub App from [Herald](https://github.com/famiglio/herald) with the `create-herald-token` action. The repository needs no private key. Herald gives the token only to a run on `main`, after a push or a manual start.

Pin an action by tag (`@v0.1.0`) or, when a workflow handles secrets, by commit SHA.

## Make a change

- Add an action as a folder of `actions/`, with an `action.yml`, its scripts and a README. Add it to the table of the root README, and add its skill to `skills/`.
- In a workflow, call an action of this repository with `$/actions/<name>`, not `./actions/<name>`: it always comes from the commit of the workflow.
- Follow the [standards](docs/standards/). They are exact copies from [Famiglio Rede](https://github.com/famiglio/rede), so do not edit them. Write a change for this project in `docs/standards/<standard>.local.md`.
- Before you open a pull request, run `pnpm lint+fmt:check` and `pnpm lint:types`.
