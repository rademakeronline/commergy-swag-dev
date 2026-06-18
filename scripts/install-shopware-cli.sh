#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"
load_env

version="${SHOPWARE_CLI_VERSION:-0.15.6}"
os="$(uname -s)"
machine="$(uname -m)"
case "${os}:${machine}" in
    Linux:x86_64|Linux:amd64) asset="shopware-cli_Linux_x86_64.tar.gz" ;;
    Linux:aarch64|Linux:arm64) asset="shopware-cli_Linux_arm64.tar.gz" ;;
    Darwin:x86_64) asset="shopware-cli_Darwin_x86_64.tar.gz" ;;
    Darwin:arm64) asset="shopware-cli_Darwin_arm64.tar.gz" ;;
    *) echo "Unsupported platform for Shopware CLI: ${os}/${machine}" >&2; exit 1 ;;
esac

mkdir -p "${ROOT_DIR}/tools"
binary="${ROOT_DIR}/tools/shopware-cli"
if [[ -x "${binary}" ]] && "${binary}" --version 2>/dev/null | grep -q "${version}"; then
    echo "Shopware CLI ${version} already installed at ${binary}"
    exit 0
fi

base="https://github.com/shopware/shopware-cli/releases/download/${version}"
tmpdir="$(mktemp -d)"
trap 'rm -rf "${tmpdir}"' EXIT
curl -fsSL "${base}/checksums.txt" -o "${tmpdir}/checksums.txt"
curl -fsSL "${base}/${asset}" -o "${tmpdir}/${asset}"

expected="$(awk -v f="${asset}" '$2 == f {print $1}' "${tmpdir}/checksums.txt")"
[[ -n "${expected}" ]] || { echo "No checksum found for ${asset}" >&2; exit 1; }
actual="$(sha256sum "${tmpdir}/${asset}" | awk '{print $1}')"
[[ "${expected}" == "${actual}" ]] || { echo "Checksum mismatch for ${asset}" >&2; exit 1; }

tar -xzf "${tmpdir}/${asset}" -C "${tmpdir}"
found="$(find "${tmpdir}" -type f -name shopware-cli -perm -111 | head -n 1)"
[[ -n "${found}" ]] || { echo "shopware-cli binary not found in archive" >&2; exit 1; }
install -m 0755 "${found}" "${binary}"
"${binary}" --version
