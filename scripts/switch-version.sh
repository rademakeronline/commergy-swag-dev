#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"
version="${1:-}"
[[ "${version}" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+([-.][A-Za-z0-9]+)?$ ]] || {
    echo "Invalid Shopware version: ${version}" >&2
    exit 2
}

cd "${ROOT_DIR}"
[[ -f .env ]] || cp .env.example .env
load_env
docker manifest inspect "${DOCKWARE_IMAGE}:${version}" >/dev/null
sed -i -E "s/^SHOPWARE_VERSION=.*/SHOPWARE_VERSION=${version}/" .env
echo "Updated .env to SHOPWARE_VERSION=${version}"
compose pull
echo "Run make down && make up. Use make destroy CONFIRM=yes for a clean database volume."
