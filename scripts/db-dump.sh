#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"
load_env
ensure_container

mkdir -p "${ROOT_DIR}/var/dumps"
stamp="$(date +%Y%m%d-%H%M%S)"
file="${ROOT_DIR}/var/dumps/shopware-${SHOPWARE_VERSION:-unknown}-${stamp}.sql"
compose exec -T "${SERVICE}" bash -lc 'mysqldump -uroot -proot shopware' > "${file}"
echo "Wrote ${file}"
