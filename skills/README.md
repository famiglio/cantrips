# cantrips Agent Skills

[Agent skills](https://agentskills.io) that teach coding agents, such as Claude Code, Codex and Cursor, how to use the actions of cantrips. Each `cantrips-configure-*` skill adds one action to the workflows of a project, pinned to a release, and says what to do when it fails.

## Skills

| Skill                                                                                             | Use it to                                             |
| ------------------------------------------------------------------------------------------------- | ----------------------------------------------------- |
| [`cantrips-configure-check-workflows`](cantrips-configure-check-workflows/SKILL.md)               | Run actionlint and zizmor on each pull request        |
| [`cantrips-configure-create-herald-token`](cantrips-configure-create-herald-token/SKILL.md)       | Get a token of famiglio-herald from Herald            |
| [`cantrips-configure-create-release`](cantrips-configure-create-release/SKILL.md)                 | Tag the version and create its GitHub release         |
| [`cantrips-configure-install-coderabbit-cli`](cantrips-configure-install-coderabbit-cli/SKILL.md) | Install a verified CodeRabbit CLI in a job            |
| [`cantrips-configure-open-version-pr`](cantrips-configure-open-version-pr/SKILL.md)               | Open the version pull request of Changesets           |
| [`cantrips-configure-setup-pnpm`](cantrips-configure-setup-pnpm/SKILL.md)                         | Set up pnpm and Node.js, and install the dependencies |

## Install

Install them in a project with the [`skills`](https://github.com/vercel-labs/skills) command:

```sh
# Every skill
npx skills add famiglio/cantrips

# One skill
npx skills add famiglio/cantrips --skill cantrips-configure-setup-pnpm
```

## Usage

Agents load a skill when the request matches its description, such as _"Set up pnpm in CI."_ You can also name it, such as _"Add the release job with `cantrips-configure-create-release`."_
