# cantrips

## 0.7.0

### Minor Changes

- [#43](https://github.com/famiglio/cantrips/pull/43) [`65446f9`](https://github.com/famiglio/cantrips/commit/65446f9982e88db25cdfdc9be7107781b8769628) Thanks [@dcdavidev](https://github.com/dcdavidev)! - `setup-pnpm` installs the dependencies through Socket Firewall, which blocks the packages that Socket knows as malware. It needs no token. Set the new `firewall` input to `false` to turn it off.

## 0.6.1

### Patch Changes

- [#29](https://github.com/famiglio/cantrips/pull/29) [`830ff24`](https://github.com/famiglio/cantrips/commit/830ff24df2b4ae0410a2619691d832770f5720bd) Thanks [@dcdavidev](https://github.com/dcdavidev)! - `create-herald-token` accepts a token with any visible characters, so a new format of GitHub tokens works. It still refuses a token with a space or a new line, and its errors say which field of the answer of Herald is wrong.

## 0.6.0

### Minor Changes

- [#25](https://github.com/famiglio/cantrips/pull/25) [`a89aceb`](https://github.com/famiglio/cantrips/commit/a89acebd7e93bb261f086fa509db00e7b44dcf25) Thanks [@dcdavidev](https://github.com/dcdavidev)! - Add agent skills, one for each action, which add it to the workflows of a project. Install them with `npx skills add famiglio/cantrips`.

- [#27](https://github.com/famiglio/cantrips/pull/27) [`9d7c96a`](https://github.com/famiglio/cantrips/commit/9d7c96aea244850c2eba24a75a9d6b860192b0f5) Thanks [@dcdavidev](https://github.com/dcdavidev)! - Add the `create-herald-token` action, which gets a token of the famiglio-herald GitHub App from Herald with the OIDC token of the job, so the repository needs no private key. `open-version-pr` takes this token in its new `token` input, instead of `client-id` and `private-key`, which still work.

## 0.5.0

### Minor Changes

- [#20](https://github.com/famiglio/cantrips/pull/20) [`752d951`](https://github.com/famiglio/cantrips/commit/752d951a3a3bec719a86d30b3e1117a1993b4ed4) Thanks [@dcdavidev](https://github.com/dcdavidev)! - Add the open-version-pr composite action, which opens or updates the version pull request of Changesets with the token of a GitHub App.

## 0.4.0

### Minor Changes

- [#17](https://github.com/famiglio/cantrips/pull/17) [`5b2f65f`](https://github.com/famiglio/cantrips/commit/5b2f65f66d185f4cceb916d9ecd912e6de03fe8a) Thanks [@dcdavidev](https://github.com/dcdavidev)! - Add the check-workflows composite action, which finds mistakes and security problems in GitHub Actions workflows and composite actions.

## 0.3.0

### Minor Changes

- [#13](https://github.com/famiglio/cantrips/pull/13) [`0979fcc`](https://github.com/famiglio/cantrips/commit/0979fcc263f46462d93b2bd2481f37c8c8e7fba4) Thanks [@dcdavidev](https://github.com/dcdavidev)! - Add the create-release composite action, which tags the version of the project and creates its GitHub release.

## 0.2.0

### Minor Changes

- [#10](https://github.com/famiglio/cantrips/pull/10) [`c15c670`](https://github.com/famiglio/cantrips/commit/c15c6703272d2ba7a3b197dbc694b002a1e19114) Thanks [@dcdavidev](https://github.com/dcdavidev)! - Add the setup-pnpm composite action, which sets up pnpm and Node.js in the versions of the project and installs its dependencies.

## 0.1.0

### Minor Changes

- [#8](https://github.com/famiglio/cantrips/pull/8) [`9913857`](https://github.com/famiglio/cantrips/commit/9913857c9846fec625b88afc6bc7b8072bb21585) Thanks [@dcdavidev](https://github.com/dcdavidev)! - Add the install-coderabbit-cli composite action, the first action of the monorepo.
