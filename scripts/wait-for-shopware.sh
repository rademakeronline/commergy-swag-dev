#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"
load_env

timeout="${1:-240}"
url="http://127.0.0.1:${HTTP_PORT:-8080}/admin"
deadline=$((SECONDS + timeout))

until curl -fsS "${url}" >/dev/null 2>&1; do
    if (( SECONDS >= deadline )); then
        echo "Shopware did not become ready within ${timeout}s at ${url}" >&2
        compose logs --tail=120 "${SERVICE}" >&2 || true
        exit 1
    fi
    sleep 3
done

echo "Shopware is reachable at ${url}"
