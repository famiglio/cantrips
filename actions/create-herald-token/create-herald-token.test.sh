#!/usr/bin/env bash
# Tests create-herald-token.sh with a fake curl, so it never calls GitHub or
# Herald. Run it from any folder: bash actions/create-herald-token/create-herald-token.test.sh
set -euo pipefail

script="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/create-herald-token.sh"
root="$(mktemp -d)"
cleanup() {
  rm -rf "${root}"
}
trap cleanup EXIT

mkdir "${root}/bin"
# Answers like GitHub for the OIDC URL, and like Herald for /token. It writes
# down each URL, each header and the audience. FAKE_OIDC_CODE, FAKE_OIDC_BODY,
# FAKE_HERALD_CODE and FAKE_HERALD_BODY choose the answers, and
# FAKE_HERALD_DOWN makes Herald unreachable.
cat > "${root}/bin/curl" << 'FAKE'
#!/usr/bin/env bash
output='' format='' url=''
while [ "$#" -gt 0 ]; do
  case "$1" in
    --output) output="$2"; shift ;;
    --write-out) format="$2"; shift ;;
    --header) printf 'header %s\n' "$(cat "${2#@}")" >> calls.txt; shift ;;
    --data-urlencode) printf 'data %s\n' "$2" >> calls.txt; shift ;;
    --max-time | --request) shift ;;
    -*) ;;
    *) url="$1" ;;
  esac
  shift
done
printf 'url %s\n' "${url}" >> calls.txt
if [[ "${url}" == */token ]]; then
  if [ -n "${FAKE_HERALD_DOWN:-}" ]; then
    printf '000'
    exit 7
  fi
  printf '%s' "${FAKE_HERALD_BODY}" > "${output}"
  printf '%s' "${FAKE_HERALD_CODE}"
else
  printf '%s' "${FAKE_OIDC_BODY}" > "${output}"
  printf '%s' "${FAKE_OIDC_CODE}"
fi
[ -n "${format}" ]
FAKE
chmod +x "${root}/bin/curl"

failures=0
count=0
ok_body='{"token":"ghs_fakeWriteToken123","expires_at":"2026-12-22T16:00:00Z"}'

# Starts a case in a new folder.
case_of() {
  count=$((count + 1))
  name="$1"
  cd "${root}" || exit 1
  mkdir "case-${count}"
  cd "case-${count}" || exit 1
  touch calls.txt output.txt
}

# Runs the script with good answers, changed by the given variables.
run() {
  code=0
  env PATH="${root}/bin:${PATH}" GITHUB_OUTPUT=output.txt \
    HERALD_URL='https://herald.example.com' \
    ACTIONS_ID_TOKEN_REQUEST_URL='https://oidc.example.com/token?api-version=2.0' \
    ACTIONS_ID_TOKEN_REQUEST_TOKEN='fake-request-token' \
    FAKE_OIDC_CODE=200 FAKE_OIDC_BODY='{"value":"fake.oidc.jwt"}' \
    FAKE_HERALD_CODE=200 FAKE_HERALD_BODY="${ok_body}" \
    "$@" bash "${script}" > log.txt 2>&1 || code=$?
}

# Checks a condition, and shows the log when it is false.
check() {
  local label="$1"
  shift
  if "$@"; then
    echo "ok   ${name}: ${label}"
  else
    failures=$((failures + 1))
    echo "FAIL ${name}: ${label}"
    sed 's/^/  | /' log.txt
  fi
}

has() {
  grep --quiet --fixed-strings -- "$2" "$1"
}

lacks() {
  ! grep --quiet --fixed-strings -- "$2" "$1"
}

case_of 'gives the token'
run
check 'exits 0' test "${code}" = 0
check 'writes the outputs' test "$(paste --serial --delimiters=, output.txt)" = 'token=ghs_fakeWriteToken123,expires-at=2026-12-22T16:00:00Z'
check 'asks for the audience of Herald' has calls.txt 'data audience=https://herald.example.com'
check 'sends the request token to GitHub' has calls.txt 'header Authorization: bearer fake-request-token'
check 'sends the OIDC token to Herald' has calls.txt 'header Authorization: Bearer fake.oidc.jwt'
check 'calls POST /token' has calls.txt 'url https://herald.example.com/token'
check 'masks the OIDC token' has log.txt '::add-mask::fake.oidc.jwt'
check 'masks the token' has log.txt '::add-mask::ghs_fakeWriteToken123'
check 'prints no token outside a mask' test "$(grep --count --fixed-strings ghs_fakeWriteToken123 log.txt)" = 1

case_of 'masks the OIDC token before the token'
run
check 'in this order' test "$(grep --line-number '::add-mask::' log.txt | cut -d: -f1 | paste --serial --delimiters=,)" = '1,2'

for bad in 'http://herald.example.com' 'https://herald.example.com/' 'https://herald.example.com/token' '' 'https://herald.example.com
::warning::x'; do
  case_of "refuses the url '${bad//$'\n'/\\n}'"
  run HERALD_URL="${bad}"
  check 'exits 1' test "${code}" = 1
  check 'names the input' has log.txt "The input 'url' of create-herald-token"
  check 'calls nothing' test ! -s calls.txt
done

case_of 'stops without id-token: write'
run ACTIONS_ID_TOKEN_REQUEST_TOKEN=
check 'exits 1' test "${code}" = 1
check 'names the permission' has log.txt "Add 'id-token: write'"
check 'calls nothing' test ! -s calls.txt

case_of 'stops when GitHub gives no OIDC token'
run FAKE_OIDC_CODE=500 FAKE_OIDC_BODY='oops'
check 'exits 1' test "${code}" = 1
check 'says so' has log.txt 'GitHub did not give the OIDC token (HTTP 500)'
check 'does not call Herald' lacks calls.txt 'url https://herald.example.com/token'

case_of 'shows the refusal of Herald'
run FAKE_HERALD_CODE=403 FAKE_HERALD_BODY='{"status":403,"detail":"The run is not in the release environment.","reason":"environment","trace_id":"abc123"}'
check 'exits 1' test "${code}" = 1
check 'shows the reason and the detail' has log.txt '::error::Herald gave no token (HTTP 403, environment). The run is not in the release environment. Trace ID: abc123.'
check 'writes no output' test ! -s output.txt

case_of 'cannot be made to run another workflow command'
run FAKE_HERALD_CODE=403 FAKE_HERALD_BODY='{"detail":"bad\n::add-mask::x 100%","reason":"r"}'
check 'escapes the new line and the percent' has log.txt 'bad%0A::add-mask::x 100%25'
check 'has one line of error' test "$(grep --count '::error::' log.txt)" = 1

case_of 'says when Herald does not answer'
run FAKE_HERALD_DOWN=1
check 'exits 1' test "${code}" = 1
check 'names the address' has log.txt 'Herald did not answer at https://herald.example.com.'

case_of 'accepts a token with other visible characters'
run FAKE_HERALD_BODY='{"token":"ghs_a.b-c~d+e/f=","expires_at":"2026-12-22T16:00:00+00:00"}'
check 'exits 0' test "${code}" = 0
check 'writes the outputs' test "$(paste --serial --delimiters=, output.txt)" = 'token=ghs_a.b-c~d+e/f=,expires-at=2026-12-22T16:00:00+00:00'

for bad in '"ghs_x\nfake=1"' '"ghs_x fake"' '""' 'null'; do
  case_of "refuses the token ${bad}"
  run FAKE_HERALD_BODY="{\"token\":${bad},\"expires_at\":\"2026-12-22T16:00:00Z\"}"
  check 'exits 1' test "${code}" = 1
  check 'names the token' has log.txt 'its token is empty, too long, or has a space or a new line'
  check 'writes no output' test ! -s output.txt
done

case_of 'refuses an expires_at that is not a date'
run FAKE_HERALD_BODY='{"token":"ghs_ok","expires_at":"soon\nfake=1"}'
check 'exits 1' test "${code}" = 1
check 'names expires_at' has log.txt 'its expires_at is not a date and time'
check 'writes no output' test ! -s output.txt

if [ "${failures}" -gt 0 ]; then
  echo "${failures} failed"
  exit 1
fi
echo 'all passed'
