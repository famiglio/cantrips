#!/usr/bin/env bash
# Tags the version of the project, and creates its GitHub release.
# The caller sets GH_TOKEN and GH_REPO and, optionally, INPUT_VERSION and
# INPUT_CHANGELOG. GitHub Actions sets GITHUB_SHA and GITHUB_OUTPUT.
set -euo pipefail

tmp_dir="$(mktemp -d)"
cleanup() {
  rm -rf "${tmp_dir}"
}
trap cleanup EXIT

fail() {
  echo "::error::$1"
  exit 1
}

nothing_to_release() {
  echo "Nothing to release: $1"
  echo 'created=false' >> "${GITHUB_OUTPUT:-/dev/null}"
  exit 0
}

if [ -z "${GH_TOKEN:-}" ]; then
  fail "The input 'token' of create-release is empty."
fi

# The version pull request removes the changesets, so one that is still here
# means that the version is not ready.
pending=0
if [ -d .changeset ]; then
  pending="$(find .changeset -name '*.md' ! -name README.md | wc -l)"
fi
if [ "${pending}" -gt 0 ]; then
  nothing_to_release "${pending} changesets wait for the version pull request."
fi

version="${INPUT_VERSION:-}"
if [ -z "${version}" ]; then
  if [ ! -f package.json ]; then
    fail "create-release needs package.json, or the input 'version'. Run actions/checkout first."
  fi
  version="$(jq --raw-output '.version // ""' package.json)"
fi
if ! [[ "${version}" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$ ]]; then
  fail "The version to release is not valid. Use one such as 1.4.0 or 2.0.0-alpha.1."
fi

# A new project has no version until its first changeset.
if [ "${version}" = '0.0.0' ]; then
  nothing_to_release 'the version is still 0.0.0.'
fi

tag="v${version}"
if gh release view "${tag}" > /dev/null 2>&1; then
  nothing_to_release "${tag} has a release already."
fi

options=(--target "${GITHUB_SHA:?GITHUB_SHA is required}" --title "${tag}")

if [ -n "${INPUT_CHANGELOG:-}" ]; then
  if [ ! -f "${INPUT_CHANGELOG}" ]; then
    fail 'The changelog of create-release does not exist.'
  fi
  # The part of the changelog between this version and the one before.
  notes="${tmp_dir}/notes.md"
  awk -v title="## ${version}" '$0 == title { found = 1; next } /^## / { found = 0 } found' "${INPUT_CHANGELOG}" > "${notes}"
  if ! grep --quiet '[^[:space:]]' "${notes}"; then
    fail "The changelog has no notes for ${version}."
  fi
  options+=(--notes-file "${notes}")
else
  options+=(--generate-notes)
fi

# A version such as 2.0.0-alpha.1 is a prerelease.
if [[ "${version}" == *-* ]]; then
  options+=(--prerelease)
fi

errors="${tmp_dir}/errors.txt"
if ! gh release create "${tag}" "${options[@]}" 2> "${errors}"; then
  # Another run created it after the check above.
  if grep --quiet --ignore-case --extended-regexp 'already[_ ]exists' "${errors}"; then
    nothing_to_release "${tag} has a release already."
  fi
  cat "${errors}" >&2
  fail "GitHub did not create the release ${tag}."
fi

{
  echo 'created=true'
  echo "tag=${tag}"
} >> "${GITHUB_OUTPUT:-/dev/null}"
