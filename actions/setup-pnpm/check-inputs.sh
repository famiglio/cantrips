#!/usr/bin/env bash
# Stops when an input of setup-pnpm is not true or false, because a typo such as
# "flase" would change what the action does without a message.
# The caller sets INPUT_CACHE, INPUT_INSTALL and INPUT_FIREWALL.
set -euo pipefail

check_boolean() {
  local name="$1" value="$2"
  if [ "${value}" != 'true' ] && [ "${value}" != 'false' ]; then
    echo "::error::The input '${name}' of setup-pnpm must be true or false."
    exit 1
  fi
}

check_boolean cache "${INPUT_CACHE:-}"
check_boolean install "${INPUT_INSTALL:-}"
check_boolean firewall "${INPUT_FIREWALL:-}"

for file in package.json .nvmrc; do
  if [ ! -f "${file}" ]; then
    echo "::error::setup-pnpm needs ${file} in the root of the repository. Run actions/checkout first."
    exit 1
  fi
done
