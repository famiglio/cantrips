#!/usr/bin/env bash
# Stops when a required input of open-version-pr is empty: GitHub does not check
# "required", and an empty secret gives an unclear error later.
# The caller sets HAS_CLIENT_ID, HAS_PRIVATE_KEY and HAS_TITLE to true or false.
set -euo pipefail

missing=0

check_present() {
  local name="$1" present="$2" hint="$3"
  if [ "${present}" != 'true' ]; then
    echo "::error::The input '${name}' of open-version-pr is empty. ${hint}"
    missing=1
  fi
}

check_present client-id "${HAS_CLIENT_ID:-}" 'Check the variable, and the environment of the job.'
check_present private-key "${HAS_PRIVATE_KEY:-}" 'Check the secret, and the environment of the job.'
check_present title "${HAS_TITLE:-}" 'Use a title such as "chore(release): version packages".'

exit "${missing}"
