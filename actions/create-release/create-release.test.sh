#!/usr/bin/env bash
# Tests create-release.sh with a fake gh, so no release is ever created.
# Run it from any folder: bash actions/create-release/create-release.test.sh
set -euo pipefail

script="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/create-release.sh"
root="$(mktemp -d)"
cleanup() {
  rm -rf "${root}"
}
trap cleanup EXIT

mkdir "${root}/bin"
# Writes down its arguments and the notes. FAKE_VIEW is the exit code of
# "gh release view", and FAKE_CREATE_ERROR makes "gh release create" fail.
cat > "${root}/bin/gh" << 'FAKE'
#!/usr/bin/env bash
if [ "$2" = 'view' ]; then
  exit "${FAKE_VIEW:-1}"
fi
printf '%s\n' "$*" > calls.txt
while [ "$#" -gt 0 ]; do
  if [ "$1" = '--notes-file' ]; then
    cp "$2" notes.txt
  fi
  shift
done
if [ -n "${FAKE_CREATE_ERROR:-}" ]; then
  echo "${FAKE_CREATE_ERROR}" >&2
  exit 1
fi
FAKE
chmod +x "${root}/bin/gh"

failures=0
count=0

# Starts a case in a new project with the given version.
project() {
  count=$((count + 1))
  name="$1"
  cd "${root}" || exit 1
  mkdir "case-${count}"
  cd "case-${count}" || exit 1
  mkdir .changeset
  echo '# Changesets' > .changeset/README.md
  echo "{ \"version\": \"$2\" }" > package.json
  printf '# demo\n\n## 1.4.0\n\n- New.\n\n## 1.3.0\n\n- Old.\n' > CHANGELOG.md
  touch calls.txt output.txt
}

# Runs the script with the given variables, and keeps its exit code.
release() {
  code=0
  env PATH="${root}/bin:${PATH}" GH_TOKEN=fake GH_REPO=famiglio/demo GITHUB_SHA=abc123 GITHUB_OUTPUT=output.txt "$@" bash "${script}" > log.txt 2>&1 || code=$?
}

# Compares the exit code, the outputs and the call to "gh release create".
expect() {
  local actual expected
  actual="$(printf '%s|%s|%s' "${code}" "$(paste --serial --delimiters=, output.txt)" "$(sed 's/--notes-file [^ ]*/--notes-file FILE/' calls.txt)")"
  expected="$1|$2|$3"
  if [ "${actual}" = "${expected}" ]; then
    echo "ok   ${name}"
  else
    failures=$((failures + 1))
    printf 'FAIL %s\n  expected %s\n  actual   %s\n' "${name}" "${expected}" "${actual}"
    sed 's/^/  | /' log.txt
  fi
}

project 'creates a release with generated notes' 1.4.0
release
expect 0 'created=true,tag=v1.4.0' 'release create v1.4.0 --target abc123 --title v1.4.0 --generate-notes'

project 'takes the notes of only this version from the changelog' 1.4.0
release INPUT_CHANGELOG=CHANGELOG.md
expect 0 'created=true,tag=v1.4.0' 'release create v1.4.0 --target abc123 --title v1.4.0 --notes-file FILE'
name='has the right notes'
code="$(grep --count 'New' notes.txt || true)$(grep --count 'Old' notes.txt || true)"
expect 10 'created=true,tag=v1.4.0' 'release create v1.4.0 --target abc123 --title v1.4.0 --notes-file FILE'

project 'marks a prerelease' 2.0.0-alpha.1
release
expect 0 'created=true,tag=v2.0.0-alpha.1' 'release create v2.0.0-alpha.1 --target abc123 --title v2.0.0-alpha.1 --generate-notes --prerelease'

project 'prefers the version input' 0.0.0
release INPUT_VERSION=3.1.0
expect 0 'created=true,tag=v3.1.0' 'release create v3.1.0 --target abc123 --title v3.1.0 --generate-notes'

project 'works without a .changeset folder' 1.4.0
rm -r .changeset
release
expect 0 'created=true,tag=v1.4.0' 'release create v1.4.0 --target abc123 --title v1.4.0 --generate-notes'

project 'waits for pending changesets' 1.4.0
echo 'pending' > .changeset/brave-cats-jump.md
release
expect 0 'created=false' ''

project 'skips 0.0.0' 0.0.0
release
expect 0 'created=false' ''

project 'skips a version that has a release' 1.4.0
release FAKE_VIEW=0
expect 0 'created=false' ''

project 'accepts that another run created the release' 1.4.0
release FAKE_CREATE_ERROR='HTTP 422: Release.tag_name already exists'
expect 0 'created=false' 'release create v1.4.0 --target abc123 --title v1.4.0 --generate-notes'

project 'fails when GitHub refuses the release' 1.4.0
release FAKE_CREATE_ERROR='HTTP 403: Resource not accessible by integration'
expect 1 '' 'release create v1.4.0 --target abc123 --title v1.4.0 --generate-notes'

project 'fails when the changelog has no notes for the version' 1.5.0
release INPUT_CHANGELOG=CHANGELOG.md
expect 1 '' ''

project 'fails when the changelog does not exist' 1.4.0
release INPUT_CHANGELOG=MISSING.md
expect 1 '' ''

project 'refuses a version that is not valid' 1.4.0
release INPUT_VERSION=v1.4.0
expect 1 '' ''

project 'fails without a token' 1.4.0
release GH_TOKEN=
expect 1 '' ''

if [ "${failures}" -gt 0 ]; then
  echo "${failures} checks failed."
  exit 1
fi
