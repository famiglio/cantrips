# 0001 Host the composite actions in one repository

- Status: accepted
- Date: 2026-12-21

## Context

Famiglio repositories copy the same workflow steps again and again, such as the install of the CodeRabbit CLI. A copy becomes wrong when the tool changes, and each repository fixes it on its own.

A composite GitHub Action holds these steps once. A repository uses it with `uses: famiglio/cantrips/actions/<name>@<ref>`.

## Decision

Keep every action in this repository, in a folder of `actions/` with the name of the action:

```text
actions/
  install-coderabbit-cli/
    action.yml
    install.sh
    README.md
```

The root package is the [Famiglio starter](https://github.com/famiglio/starter) baseline. It has no application code: pnpm and the `@famiglio/*` packages only check the repository.

## Consequences

- One pull request changes an action for every repository that uses it.
- A workflow names the action by its folder: `famiglio/cantrips/actions/<name>@<ref>`.
- The actions are not npm packages, so `actions/` does not need a `package.json` of its own, and the pnpm workspace stays single-package.
- A caller pins a tag or a commit SHA. A tag that moves changes every caller at once, so a workflow that handles secrets pins a SHA.
