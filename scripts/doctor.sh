#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"
load_env

failures=0
warn() { echo "WARN: $*"; }
ok() { echo "OK: $*"; }
fail() { echo "FAIL: $*" >&2; failures=$((failures + 1)); }

for cmd in git docker make curl tar unzip sed awk; do
    if require_cmd "${cmd}"; then ok "${cmd} found"; else fail "${cmd} missing"; fi
done

if command -v jq >/dev/null 2>&1; then ok "jq found"; else warn "jq missing; scripts fall back to sed where possible"; fi

docker info >/dev/null 2>&1 && ok "Docker daemon reachable" || fail "Docker daemon is not reachable"
docker compose version >/dev/null 2>&1 && ok "$(docker compose version)" || fail "Docker Compose v2+ is required"

arch="$(uname -m)"
case "${arch}" in
    x86_64|amd64|aarch64|arm64) ok "Architecture ${arch} supported by pinned image" ;;
    *) fail "Unsupported architecture ${arch}; expected amd64 or arm64" ;;
esac

if grep -qi microsoft /proc/version 2>/dev/null; then
    ok "WSL detected"
    case "${ROOT_DIR}" in
        /mnt/*) warn "Project is under /mnt. Use the Linux filesystem for better Docker bind-mount performance." ;;
    esac
fi

[[ -f "${ROOT_DIR}/.env" ]] && ok ".env exists" || warn ".env missing; run cp .env.example .env"
[[ -w "${ROOT_DIR}" ]] && ok "Project directory writable" || fail "Project directory is not writable"

for port_var in HTTP_PORT HTTPS_PORT DB_PORT SSH_PORT MAILCATCHER_PORT ADMINER_PORT PIMPMYLOG_PORT ADMIN_WATCH_PORT STOREFRONT_WATCH_PORT STOREFRONT_HMR_PORT; do
    port="${!port_var:-}"
    if [[ -n "${port}" ]]; then
        if ss -ltn "( sport = :${port} )" 2>/dev/null | grep -q ":${port}"; then
            warn "Port ${port} (${port_var}) appears to be in use"
        else
            ok "Port ${port} (${port_var}) available"
        fi
    fi
done

compose config >/dev/null && ok "compose.yaml is valid" || fail "compose.yaml is invalid"

image="${DOCKWARE_IMAGE:-dockware/shopware}:${SHOPWARE_VERSION:-6.7.11.0}"
if docker manifest inspect "${image}" >/dev/null 2>&1; then
    ok "Pinned image available: ${image}"
else
    fail "Pinned image not available: ${image}"
fi

if container_running; then
    ok "Shopware container is running"
    shopware_exec 'bin/console --version' || fail "bin/console --version failed"
    shopware_exec 'php -v | head -n 1' || fail "PHP version check failed"
    shopware_exec 'node --version' || warn "Node version check failed"
    shopware_exec 'composer --version' || warn "Composer version check failed"
else
    warn "Shopware container is not running; container version checks skipped"
fi

if [[ -x "${ROOT_DIR}/tools/shopware-cli" ]]; then
    "${ROOT_DIR}/tools/shopware-cli" --version || warn "Shopware CLI exists but version command failed"
else
    warn "Shopware CLI not installed locally; run make shopware-cli-install"
fi

docker system df || warn "Could not read Docker resource usage"

if [[ "${failures}" -gt 0 ]]; then
    echo "Doctor failed with ${failures} error(s)." >&2
    exit 1
fi

echo "Doctor completed."
