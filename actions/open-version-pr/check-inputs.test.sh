#!/usr/bin/env bash
# Tests check-inputs.sh of open-version-pr with every mix of credentials.
# Run it from any folder: bash actions/open-version-pr/check-inputs.test.sh
set -euo pipefail

script="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check-inputs.sh"
failures=0

# Runs the script with HAS_TOKEN, HAS_CLIENT_ID, HAS_PRIVATE_KEY and HAS_TITLE,
# and compares its exit code and its message.
expect() {
  local name="$1" token="$2" client_id="$3" private_key="$4" title="$5" code="$6" message="$7" log actual=0
  log="$(HAS_TOKEN="${token}" HAS_CLIENT_ID="${client_id}" HAS_PRIVATE_KEY="${private_key}" HAS_TITLE="${title}" bash "${script}" 2>&1)" || actual=$?
  if [ "${actual}" = "${code}" ] && [[ "${log}" == *"${message}"* ]]; then
    echo "ok   ${name}"
  else
    failures=$((failures + 1))
    printf 'FAIL %s\n  expected %s and "%s"\n  actual   %s and "%s"\n' "${name}" "${code}" "${message}" "${actual}" "${log}"
  fi
}

expect 'accepts the app inputs' false true true true 0 ''
expect 'accepts a token' true false false true 0 ''
expect 'refuses a token with the app inputs' true true true true 1 'and not both'
expect 'refuses a token with only the client ID' true true false true 1 'and not both'
expect 'refuses a token with only the private key' true false true true 1 'and not both'
expect 'refuses only the client ID' false true false true 1 "'private-key' of open-version-pr is empty"
expect 'refuses only the private key' false false true true 1 "'client-id' of open-version-pr is empty"
expect 'refuses no credentials' false false false true 1 "Give open-version-pr the input 'token'"
expect 'refuses an empty title' true false false false 1 "'title' of open-version-pr is empty"
expect 'reports both problems at once' false false false false 1 "'title' of open-version-pr is empty"

if [ "${failures}" -gt 0 ]; then
  echo "${failures} failed"
  exit 1
fi
echo 'all passed'
