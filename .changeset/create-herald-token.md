---
'cantrips': minor
---

Add the `create-herald-token` action, which gets a token of the famiglio-herald GitHub App from Herald with the OIDC token of the job, so the repository needs no private key. `open-version-pr` takes this token in its new `token` input, instead of `client-id` and `private-key`, which still work.
