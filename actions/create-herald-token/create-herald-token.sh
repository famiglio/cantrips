#!/usr/bin/env bash
# Gets a token of the famiglio-herald GitHub App from Herald: it asks GitHub
# for the OIDC token of the job, with the address of Herald as the audience,
# and sends it to POST /token.
# The caller sets HERALD_URL. GitHub sets ACTIONS_ID_TOKEN_REQUEST_URL and
# ACTIONS_ID_TOKEN_REQUEST_TOKEN when the job has "id-token: write".
set -euo pipefail

# Escapes a text for a workflow command, so it cannot start another one.
escape() {
  local text="$1"
  text="${text//'%'/'%25'}"
  text="${text//$'\r'/'%0D'}"
  text="${text//$'\n'/'%0A'}"
  printf '%s' "${text}"
}

if ! command -v jq > /dev/null; then
  echo '::error::create-herald-token needs jq, which GitHub-hosted runners have. Install it on this runner.'
  exit 1
fi

url="${HERALD_URL:-}"
if ! [[ "${url}" =~ ^https://[A-Za-z0-9.-]+(:[0-9]+)?$ ]]; then
  echo "::error::The input 'url' of create-herald-token must be the https address of Herald, without a path or a slash at the end, such as https://herald.example.com."
  exit 1
fi

if [ -z "${ACTIONS_ID_TOKEN_REQUEST_URL:-}" ] || [ -z "${ACTIONS_ID_TOKEN_REQUEST_TOKEN:-}" ]; then
  echo "::error::GitHub gives no OIDC token to this job. Add 'id-token: write' to the permissions of the job. A pull request from a fork never gets one."
  exit 1
fi

work="$(mktemp -d)"
cleanup() {
  rm -rf "${work}"
}
trap cleanup EXIT
umask 077

# The headers go through files, so no token is in the arguments of curl.
printf 'Authorization: bearer %s\n' "${ACTIONS_ID_TOKEN_REQUEST_TOKEN}" > "${work}/github-header"

code="$(curl --silent --max-time 30 --get \
  --header "@${work}/github-header" \
  --data-urlencode "audience=${url}" \
  --output "${work}/oidc.json" --write-out '%{http_code}' \
  "${ACTIONS_ID_TOKEN_REQUEST_URL}")" || code='000'
oidc="$(jq --raw-output '.value // empty' "${work}/oidc.json" 2> /dev/null || true)"
if [ "${code}" != '200' ] || [ -z "${oidc}" ]; then
  echo "::error::GitHub did not give the OIDC token (HTTP ${code}). Try again later."
  exit 1
fi
echo "::add-mask::${oidc}"

printf 'Authorization: Bearer %s\n' "${oidc}" > "${work}/herald-header"

code="$(curl --silent --max-time 60 --request POST \
  --header "@${work}/herald-header" \
  --output "${work}/herald.json" --write-out '%{http_code}' \
  "${url}/token")" || code='000'

if [ "${code}" != '200' ]; then
  # Herald answers errors as Problem Details, with the reason and a trace ID.
  reason="$(jq --raw-output '.reason // empty' "${work}/herald.json" 2> /dev/null || true)"
  detail="$(jq --raw-output '.detail // empty' "${work}/herald.json" 2> /dev/null || true)"
  trace="$(jq --raw-output '.trace_id // empty' "${work}/herald.json" 2> /dev/null || true)"
  if [ "${code}" = '000' ]; then
    detail="Herald did not answer at ${url}."
  fi
  echo "::error::Herald gave no token (HTTP ${code}$([ -n "${reason}" ] && printf ', %s' "$(escape "${reason}")")). $(escape "${detail}")$([ -n "${trace}" ] && printf ' Trace ID: %s.' "$(escape "${trace}")")"
  exit 1
fi

token="$(jq --raw-output '.token // empty' "${work}/herald.json" 2> /dev/null || true)"
expires="$(jq --raw-output '.expires_at // empty' "${work}/herald.json" 2> /dev/null || true)"
# Any visible characters, so a new format of GitHub tokens still works, but
# no space or new line, which could add another output.
if [ -z "${token}" ] || [ "${#token}" -gt 4096 ] || ! [[ "${token}" =~ ^[[:graph:]]+$ ]]; then
  echo "::error::Herald answered 200, but its token is empty, too long, or has a space or a new line (${#token} characters). Check the version of Herald."
  exit 1
fi
if ! [[ "${expires}" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:.]+(Z|[+-][0-9:]+)$ ]]; then
  echo '::error::Herald answered 200, but its expires_at is not a date and time. Check the version of Herald.'
  exit 1
fi
echo "::add-mask::${token}"

{
  echo "token=${token}"
  echo "expires-at=${expires}"
} >> "${GITHUB_OUTPUT}"
echo "Herald gave a token that expires at ${expires}."
