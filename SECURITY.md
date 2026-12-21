# Security policy

## Report a vulnerability

Do not open a public issue, discussion or pull request. Report it in private, in one of these ways:

1. Use the [private form](https://github.com/famiglio/cantrips/security/advisories/new) on GitHub.
2. Write to <info@dcdavidev.me>, with the subject `[SECURITY] cantrips: <short summary>`.

Say which file has the problem, how to reproduce it, and what an attacker could do with it.

We answer within 3 business days, and share our assessment within 10 business days.

## Supported versions

Only the latest commit on `main` gets fixes. A workflow that pins an old tag or commit SHA does not get them by itself: update the pin.

## Scope

In scope: the actions of `actions/`, the scripts that they run, and the configuration of this repository.

Out of scope: the repositories and workflows that use an action, and vulnerabilities in third-party tools. Report those to their maintainers.
