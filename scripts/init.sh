#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"

cd "${ROOT_DIR}"
if [[ ! -f .env ]]; then
    cp .env.example .env
    echo "Created .env from .env.example"
fi
load_env

"${SCRIPT_DIR}/doctor.sh"
docker manifest inspect "${DOCKWARE_IMAGE}:${SHOPWARE_VERSION}" >/dev/null
compose pull
compose up -d
"${SCRIPT_DIR}/wait-for-shopware.sh" 300
rm -rf custom/plugins/DockwareSamplePlugin custom/plugins/SwagPlatformDemoData custom/plugins/.gitignore
compose exec -T --user root "${SERVICE}" bash -lc "chown -R $(id -u):$(id -g) /var/www/html/custom/plugins" || true
compose exec -T "${SERVICE}" bash -lc "mysql -h127.0.0.1 -uroot -proot shopware -e \"update sales_channel_domain set url='http://localhost:${HTTP_PORT:-8080}' where url like 'http://localhost%';\"" >/dev/null
shopware_exec 'bin/console --version'
shopware_exec 'bin/console plugin:refresh'
shopware_exec 'bin/console cache:clear'
"${SCRIPT_DIR}/smoke-test.sh" --quick

cat <<INFO

Development environment is ready.
Storefront:      http://localhost:${HTTP_PORT}
Administration: http://localhost:${HTTP_PORT}/admin
Admin login:    ${SHOPWARE_ADMIN_USER:-admin} / ${SHOPWARE_ADMIN_PASSWORD:-shopware}
Mailcatcher:    http://localhost:${MAILCATCHER_PORT:-1080}
Adminer:        http://localhost:${ADMINER_PORT:-8081}
MySQL:          127.0.0.1:${DB_PORT:-3307}
SSH/SFTP:       dockware@127.0.0.1:${SSH_PORT:-2222}
Shopware:       ${SHOPWARE_VERSION}
Dockware image: ${DOCKWARE_IMAGE}:${SHOPWARE_VERSION}
INFO
