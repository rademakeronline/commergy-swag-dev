#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"
load_env
quick="${1:-}"
cleanup_smoke() {
    rm -rf "${ROOT_DIR}/custom/plugins/SmokeTestPlugin" "${ROOT_DIR}/custom/plugins/SmokeTestTheme"
}
trap cleanup_smoke EXIT

compose config >/dev/null
docker manifest inspect "${DOCKWARE_IMAGE:-dockware/shopware}:${SHOPWARE_VERSION:-6.7.11.0}" >/dev/null
ensure_container
"${SCRIPT_DIR}/wait-for-shopware.sh" 300
rm -rf "${ROOT_DIR}/custom/plugins/DockwareSamplePlugin" "${ROOT_DIR}/custom/plugins/SwagPlatformDemoData" "${ROOT_DIR}/custom/plugins/.gitignore"
compose exec -T --user root "${SERVICE}" bash -lc "chown -R $(id -u):$(id -g) /var/www/html/custom/plugins" || true
compose exec -T "${SERVICE}" bash -lc "mysql -h127.0.0.1 -uroot -proot shopware -e \"update sales_channel_domain set url='http://localhost:${HTTP_PORT:-8080}' where url like 'http://localhost%';\"" >/dev/null
shopware_exec 'bin/console --version'
shopware_exec 'bin/console list system >/dev/null'
shopware_exec 'bin/console plugin:refresh'
shopware_exec 'bin/console cache:clear'
storefront_code="$(curl -sS -o /dev/null -w '%{http_code}' "http://localhost:${HTTP_PORT:-8080}/")"
admin_code="$(curl -sS -o /dev/null -w '%{http_code}' "http://127.0.0.1:${HTTP_PORT:-8080}/admin")"
echo "Storefront HTTP ${storefront_code}"
echo "Administration HTTP ${admin_code}"
[[ "${admin_code}" == "200" ]] || { echo "Administration did not return HTTP 200" >&2; exit 1; }
[[ "${storefront_code}" =~ ^(200|301|302)$ ]] || { echo "Unexpected Storefront HTTP status ${storefront_code}" >&2; exit 1; }

if [[ "${quick}" != "--quick" ]]; then
    "${SCRIPT_DIR}/create-plugin.sh" SmokeTestPlugin Smoke --refresh
    shopware_exec 'bin/console plugin:install SmokeTestPlugin --activate'
    "${SCRIPT_DIR}/test-extensions.sh" SmokeTestPlugin
    "${SCRIPT_DIR}/create-theme.sh" SmokeTestTheme Smoke --refresh
    shopware_exec 'bin/console plugin:install SmokeTestTheme --activate'
    shopware_exec 'bin/console theme:refresh && bin/console theme:compile'
    "${SCRIPT_DIR}/validate-extensions.sh"
fi

echo "Smoke test completed."
