#!/usr/bin/env bash
# Stops when the inputs of open-version-pr are empty or do not fit together:
# GitHub does not check "required", and an empty secret gives an unclear error
# later. It takes a token, or both the client ID and the private key of the
# GitHub App, and never a mix.
# The caller sets HAS_TOKEN, HAS_CLIENT_ID, HAS_PRIVATE_KEY and HAS_TITLE to
# true or false.
set -euo pipefail

missing=0

fail() {
  echo "::error::$1"
  missing=1
}

token="${HAS_TOKEN:-false}"
client_id="${HAS_CLIENT_ID:-false}"
private_key="${HAS_PRIVATE_KEY:-false}"

if [ "${token}" = 'true' ]; then
  if [ "${client_id}" = 'true' ] || [ "${private_key}" = 'true' ]; then
    fail "Give open-version-pr the input 'token', or 'client-id' and 'private-key', and not both."
  fi
elif [ "${client_id}" = 'true' ] && [ "${private_key}" != 'true' ]; then
  fail "The input 'private-key' of open-version-pr is empty. Check the secret, and the environment of the job."
elif [ "${client_id}" != 'true' ] && [ "${private_key}" = 'true' ]; then
  fail "The input 'client-id' of open-version-pr is empty. Check the variable, and the environment of the job."
elif [ "${client_id}" != 'true' ]; then
  fail "Give open-version-pr the input 'token', such as the output of create-herald-token, or 'client-id' and 'private-key'. If you gave them, check the secret, the variable, and the environment of the job."
fi

if [ "${HAS_TITLE:-false}" != 'true' ]; then
  fail "The input 'title' of open-version-pr is empty. Use a title such as \"chore(release): version packages\"."
fi

exit "${missing}"
