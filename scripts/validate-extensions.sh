#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"
load_env

[[ -x "${ROOT_DIR}/tools/shopware-cli" ]] || "${SCRIPT_DIR}/install-shopware-cli.sh"
mkdir -p "${ROOT_DIR}/var/artifacts" "${ROOT_DIR}/var/reports"

failures=0
for ext in "${ROOT_DIR}/custom/plugins"/*; do
    [[ -d "${ext}" ]] || continue
    [[ -f "${ext}/composer.json" || -f "${ext}/manifest.xml" ]] || continue
    name="$(basename "${ext}")"
    echo "Validating ${name}"
    if [[ -f "${ext}/composer.json" ]]; then
        (cd "${ext}" && composer validate --no-check-publish) || failures=$((failures + 1))
    fi
    while IFS= read -r -d '' file; do
        php -l "${file}" >/dev/null || failures=$((failures + 1))
    done < <(find "${ext}" -name '*.php' -print0)
    if [[ -f "${ext}/phpunit.xml.dist" ]]; then
        "${SCRIPT_DIR}/test-extensions.sh" "${name}" || failures=$((failures + 1))
    fi
    if "${ROOT_DIR}/tools/shopware-cli" extension validate "${ext}"; then
        :
    else
        echo "Shopware CLI validation failed for ${name}" >&2
        failures=$((failures + 1))
    fi
    if [[ "${BUILD_ONLY:-0}" == "1" || "${BUILD_ARCHIVES:-1}" == "1" ]]; then
        out="${ROOT_DIR}/var/artifacts/${name}"
        rm -rf "${out}"
        mkdir -p "${out}"
        (cd "${out}" && "${ROOT_DIR}/tools/shopware-cli" extension zip "${ext}" --disable-git) || failures=$((failures + 1))
        archive="$(find "${out}" -maxdepth 1 -name '*.zip' | head -n 1)"
        if [[ -n "${archive}" ]]; then
            unzip -Z1 "${archive}" | tee "${ROOT_DIR}/var/reports/${name}-archive.txt" >/dev/null
            forbidden="$(unzip -Z1 "${archive}" | grep -E '(^|/)(\.git|\.github|tests|node_modules|\.env|var/dumps|var/reports|var/artifacts|vendor/composer/cache)' || true)"
            if [[ -n "${forbidden}" ]]; then
                echo "${forbidden}" >&2
                echo "Archive contains forbidden development files: ${archive}" >&2
                failures=$((failures + 1))
            fi
        else
            echo "No archive produced for ${name}" >&2
            failures=$((failures + 1))
        fi
    fi
done

[[ "${failures}" -eq 0 ]] || exit 1
echo "Extension validation completed."
