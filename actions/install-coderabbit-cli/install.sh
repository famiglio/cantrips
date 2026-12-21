#!/usr/bin/env bash
# Installs the CodeRabbit CLI for Linux x86_64.
# The caller sets CODERABBIT_VERSION and, optionally, CODERABBIT_INSTALL_DIR.
set -euo pipefail

if [ "$(uname -s)" != 'Linux' ] || [ "$(uname -m)" != 'x86_64' ]; then
  echo "::error::install-coderabbit-cli supports Linux x86_64 only (found $(uname -s) $(uname -m))."
  exit 1
fi

version="${CODERABBIT_VERSION:?CODERABBIT_VERSION is required}"
install_dir="${CODERABBIT_INSTALL_DIR:-${HOME}/.local/bin}"

if ! [[ "${version}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "::error::Invalid CodeRabbit CLI version '${version}'. Use a version such as 1.20261221.1."
  exit 1
fi

if [[ "${install_dir}" == *$'\n'* ]]; then
  echo '::error::The install folder must not contain a newline.'
  exit 1
fi

tmp_dir="$(mktemp -d)"
cleanup() {
  rm -rf "${tmp_dir}"
}
trap cleanup EXIT
base_url="https://cli.coderabbit.ai/releases/${version}"

cat > "${tmp_dir}/release-key.pem" << 'EOF'
-----BEGIN PUBLIC KEY-----
MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEDj0sJZozvgeVR3GWLNg2gjqZAHCA
EDoNitQJQkf1EZeM/52fQexwqMl+kUNI7CKlW6Onn6zk87eOUfq5F4lxmg==
-----END PUBLIC KEY-----
EOF

curl --fail --silent --show-error --location "${base_url}/SHA256SUMS" --output "${tmp_dir}/SHA256SUMS"
curl --fail --silent --show-error --location "${base_url}/SHA256SUMS.sig" --output "${tmp_dir}/SHA256SUMS.sig"
curl --fail --silent --show-error --location "${base_url}/VERSION" --output "${tmp_dir}/VERSION"
curl --fail --silent --show-error --location "${base_url}/coderabbit-linux-x64.zip" --output "${tmp_dir}/coderabbit-linux-x64.zip"

openssl dgst -sha256 -verify "${tmp_dir}/release-key.pem" -signature "${tmp_dir}/SHA256SUMS.sig" "${tmp_dir}/SHA256SUMS"
test "$(cat "${tmp_dir}/VERSION")" = "${version}"
(
  cd "${tmp_dir}" || exit 1
  grep '  \./VERSION$' SHA256SUMS | sha256sum -c -
  grep '  \./coderabbit-linux-x64\.zip$' SHA256SUMS | sha256sum -c -
)

mkdir -p "${install_dir}"
unzip -q -o "${tmp_dir}/coderabbit-linux-x64.zip" coderabbit -d "${install_dir}"
chmod +x "${install_dir}/coderabbit"

if [ -n "${GITHUB_PATH:-}" ]; then
  echo "${install_dir}" >> "${GITHUB_PATH}"
fi

if [ -n "${GITHUB_OUTPUT:-}" ]; then
  {
    echo "path=${install_dir}/coderabbit"
    echo "version=${version}"
  } >> "${GITHUB_OUTPUT}"
fi
