# cantrips

Reusable composite GitHub Actions for the Famiglio ecosystem. Each action is a folder in `actions/`, with an `action.yml`, the scripts that it runs, and a README.

Node.js and pnpm are only for the tools that check the whole repository. Their configurations come from the `@famiglio/*` packages of [Famiglio Spellbook](https://github.com/famiglio/spellbook): change a shared rule there, and not here.

## Commands

- Install: `pnpm install`
- Check the code and the format: `pnpm lint+fmt:check`
- Fix the code and the format: `pnpm lint+fmt:fix`
- Check the types: `pnpm lint:types`
- Check the configuration files: `pnpm validate:configs`
- Check the agent skills: `pnpm validate:skills`
- Test the scripts of the actions: `pnpm test` (needs `jq`)

Do not run `pnpm commit`: it waits for a person. Write the message with `git commit -m`.

## Layout

- `actions/<name>/action.yml`: the inputs, the outputs and the steps of the action.
- `actions/<name>/README.md`: how to use it, with an example.
- `actions/<name>/*.sh`: the shell steps, called with `${{ github.action_path }}`.
- `skills/cantrips-configure-<name>/SKILL.md`: the agent skill that adds the action to a workflow.

An action that downloads a tool must pin its version, verify its checksum or signature, and fail with a clear message on an unsupported platform.

## Standards

Read the standard that covers your work. If `docs/standards/` also has a `<standard>.local.md` file, read it too: it has the changes of this project, and wins.

The other files in `docs/standards/` are exact copies from [Famiglio Rede](https://github.com/famiglio/rede). Do not edit them.

### Work together

- [Work on an issue](docs/standards/work-on-issue.md), from rede 0.39.0
- [Planning](docs/standards/planning.md), from rede 0.39.0
- [Git commits](docs/standards/git-commits.md), from rede 0.39.0
- [Commit messages](docs/standards/commit-messages.md), from rede 0.39.0
- [Pull requests](docs/standards/pull-requests.md), from rede 0.39.0
- [Documentation](docs/standards/documentation.md), from rede 0.39.0
- [AI agents](docs/standards/ai-agents.md), from rede 0.39.0

### Set up a repository

- [Repository](docs/standards/repository.md), from rede 0.39.0
- [Development environment](docs/standards/development-environment.md), from rede 0.39.0
- [Branch protection](docs/standards/branch-protection.md), from rede 0.39.0
- [Workflows](docs/standards/workflows.md), from rede 0.39.0
- [Quality checks](docs/standards/quality-checks.md), from rede 0.39.0
- [Dependencies](docs/standards/dependencies.md), from rede 0.39.0
- [package.json](docs/standards/packagejson.md), from rede 0.39.0
- [Scripts](docs/standards/scripts.md), from rede 0.39.0
- [Skills](docs/standards/skills.md), from rede 0.39.0
- [Monorepos](docs/standards/monorepos.md), from rede 0.39.0
- [Releases](docs/standards/releases.md), from rede 0.39.0

### Write code

- [File names](docs/standards/filenames.md), from rede 0.39.0
- [JavaScript](docs/standards/javascript.md), from rede 0.39.0
- [TypeScript](docs/standards/typescript.md), from rede 0.39.0
- [Code structure](docs/standards/code-structure.md), from rede 0.39.0
- [Testing](docs/standards/testing.md), from rede 0.39.0
- [Error handling](docs/standards/error-handling.md), from rede 0.39.0
- [Input validation](docs/standards/input-validation.md), from rede 0.39.0
- [Logging](docs/standards/logging.md), from rede 0.39.0

### Use a language or a tool

- [Node.js](docs/standards/nodejs.md), from rede 0.39.0

### Keep it safe

- [Secrets](docs/standards/secrets.md), from rede 0.39.0
- [Vulnerabilities](docs/standards/vulnerabilities.md), from rede 0.39.0
- [Runtime configuration](docs/standards/runtime-configuration.md), from rede 0.39.0
