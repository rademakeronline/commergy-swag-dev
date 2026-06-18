#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"
load_env
ensure_container

target="${ROOT_DIR}/var/shopware-source"
tmp="${ROOT_DIR}/var/shopware-source.tmp"
rm -rf "${tmp}"
mkdir -p "${tmp}" "${target}"

cid="$(compose ps -q "${SERVICE}")"
docker cp "${cid}:/var/www/html/." "${tmp}/"
rm -rf "${tmp}/custom/plugins" "${tmp}/.git" "${tmp}/.env" "${tmp}/var/cache" "${tmp}/var/log"
rm -rf "${target:?}/"*
cp -a "${tmp}/." "${target}/"
rm -rf "${tmp}"
echo "Shopware source copied to ${target}"
