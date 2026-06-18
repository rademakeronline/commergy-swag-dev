#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"

name="${1:-}"
vendor="${2:-}"
refresh="${3:-}"
pascal_case "${name}" || { echo "Plugin NAME must be PascalCase, e.g. AcmeExamplePlugin" >&2; exit 2; }
vendor_name "${vendor}" || { echo "VENDOR must be PascalCase, e.g. Acme" >&2; exit 2; }

target="${ROOT_DIR}/custom/plugins/${name}"
if [[ ! -w "${ROOT_DIR}/custom/plugins" ]] && container_running; then
    compose exec -T --user root "${SERVICE}" bash -lc "chown -R $(id -u):$(id -g) /var/www/html/custom/plugins" || true
fi
[[ ! -e "${target}" ]] || { echo "Refusing to overwrite existing directory: ${target}" >&2; exit 2; }
[[ -w "${ROOT_DIR}/custom/plugins" ]] || { echo "custom/plugins is not writable by the current user" >&2; exit 1; }

package_vendor="$(package_name "${vendor}")"
package_plugin="$(package_name "${name}")"
namespace="${vendor}\\${name}"
namespace_json="${vendor}\\\\${name}"

cp -a "${ROOT_DIR}/templates/plugin/." "${target}/"
find "${target}" -depth -name '*__PLUGIN_NAME__*' | while read -r path; do
    mv "${path}" "${path/__PLUGIN_NAME__/${name}}"
done
grep -rl '__PLUGIN_NAME__\|__VENDOR__\|__NAMESPACE__\|__NAMESPACE_JSON__\|__PACKAGE_NAME__' "${target}" | while read -r file; do
    sed -i \
        -e "s/__PLUGIN_NAME__/${name}/g" \
        -e "s/__VENDOR__/${vendor}/g" \
        -e "s#__NAMESPACE_JSON__#${namespace_json//\\/\\\\}#g" \
        -e "s#__NAMESPACE__#${namespace//\\/\\\\}#g" \
        -e "s#__PACKAGE_NAME__#${package_vendor}/${package_plugin}#g" \
        "${file}"
done

echo "Created plugin ${name} at ${target}"
if [[ "${refresh}" == "--refresh" ]] && container_running; then
    shopware_exec 'bin/console plugin:refresh'
fi
