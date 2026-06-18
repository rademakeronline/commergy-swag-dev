#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
COMPOSE=(docker compose)
SERVICE="${SERVICE:-shopware}"

load_env() {
    if [[ -f "${ROOT_DIR}/.env" ]]; then
        set -a
        # shellcheck disable=SC1091
        source "${ROOT_DIR}/.env"
        set +a
    elif [[ -f "${ROOT_DIR}/.env.example" ]]; then
        set -a
        # shellcheck disable=SC1091
        source "${ROOT_DIR}/.env.example"
        set +a
    fi
}

require_cmd() {
    command -v "$1" >/dev/null 2>&1 || {
        echo "Missing required command: $1" >&2
        return 1
    }
}

compose() {
    (cd "${ROOT_DIR}" && "${COMPOSE[@]}" "$@")
}

container_running() {
    [[ -n "$(compose ps -q "${SERVICE}" 2>/dev/null)" ]] && [[ "$(compose ps --status running -q "${SERVICE}" 2>/dev/null)" != "" ]]
}

ensure_container() {
    if ! container_running; then
        compose up -d
    fi
}

shopware_exec() {
    compose exec -T "${SERVICE}" bash -lc "cd /var/www/html && $*"
}

tools_cli() {
    "${ROOT_DIR}/tools/shopware-cli" "$@"
}

pascal_case() {
    [[ "${1:-}" =~ ^[A-Z][A-Za-z0-9]*$ ]]
}

vendor_name() {
    [[ "${1:-}" =~ ^[A-Z][A-Za-z0-9]*$ ]]
}

package_name() {
    printf '%s' "$1" | sed -E 's/([a-z0-9])([A-Z])/\1-\2/g' | tr '[:upper:]' '[:lower:]'
}
