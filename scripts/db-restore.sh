#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"
load_env
ensure_container

file="${1:-}"
[[ -f "${file}" ]] || { echo "Dump file not found: ${file}" >&2; exit 2; }
compose exec -T "${SERVICE}" bash -lc 'mysql -uroot -proot shopware' < "${file}"
shopware_exec 'bin/console cache:clear'
echo "Restored ${file}"
