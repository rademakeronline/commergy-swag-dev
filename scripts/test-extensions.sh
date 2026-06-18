#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"
load_env
ensure_container

filter="${1:-}"
base="${ROOT_DIR}/custom/plugins"
found=0
for ext in "${base}"/*; do
    [[ -d "${ext}" ]] || continue
    name="$(basename "${ext}")"
    [[ -z "${filter}" || "${name}" == "${filter}" ]] || continue
    if [[ -f "${ext}/phpunit.xml.dist" ]]; then
        found=1
        shopware_exec "cd custom/plugins/${name} && if [[ -x vendor/bin/phpunit ]]; then vendor/bin/phpunit -c phpunit.xml.dist; else /var/www/html/vendor/bin/phpunit -c phpunit.xml.dist; fi"
    fi
done

if [[ "${found}" -eq 0 ]]; then
    echo "No extension PHPUnit configuration found."
fi
