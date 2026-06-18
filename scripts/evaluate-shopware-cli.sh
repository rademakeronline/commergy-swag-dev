#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"
load_env

[[ -x "${ROOT_DIR}/tools/shopware-cli" ]] || "${SCRIPT_DIR}/install-shopware-cli.sh"
report="${ROOT_DIR}/docs/shopware-cli-evaluation.md"
tmp="${ROOT_DIR}/var/reports/shopware-cli-eval"
rm -rf "${tmp}"
mkdir -p "${tmp}" "$(dirname "${report}")"

cli="${ROOT_DIR}/tools/shopware-cli"
{
    echo "# Shopware CLI Evaluation"
    echo
    echo "- Prüfdatum: $(date -Iseconds)"
    echo "- Betriebssystem: $(uname -s)"
    echo "- Architektur: $(uname -m)"
    echo "- Docker: $(docker version --format '{{.Client.Version}}' 2>/dev/null || true)"
    echo "- Docker Compose: $(docker compose version --short 2>/dev/null || true)"
    echo "- Shopware CLI: $("${cli}" --version 2>&1 | head -n 1)"
    echo "- Getestete Shopware-Version: ${SHOPWARE_VERSION:-6.7.11.0}"
    echo
    echo "## Getestete Kommandos"
    for cmd in "--version" "--help" "project --help" "extension --help" "project create --help" "project dev --help" "project console --help" "project admin-build --help" "project admin-watch --help" "project storefront-build --help" "project storefront-watch --help"; do
        echo
        echo "### shopware-cli ${cmd}"
        if "${cli}" ${cmd} >"${tmp}/${cmd// /_}.txt" 2>&1; then
            echo "Ergebnis: erfolgreich"
        else
            echo "Ergebnis: fehlgeschlagen oder nicht vorhanden"
        fi
        sed -n '1,80p' "${tmp}/${cmd// /_}.txt" | sed 's/^/    /'
    done
    echo
    echo "## Bewertung"
    echo
    echo "Stabil nutzbar sind die eigenständigen CLI-Funktionen wie Versionsausgabe, Help, Extension-Validierung und Extension-Build/Zip, sofern sie in der installierten Release-Version vorhanden sind."
    echo
    echo "Die vollständige Entwicklungssteuerung über project dev wird nur empfohlen, wenn die oben gelisteten project-Kommandos in einer stabilen Release-Version vorhanden sind und ein nichtinteraktiver, reproduzierbarer Docker-Workflow erfolgreich getestet wurde."
    echo
    echo "## Vergleich mit Dockware"
    echo
    echo "Dockware stellt aktuell eine sofort lauffähige Shopware-Installation mit MySQL, Mailcatcher, Adminer, Watchern und bekannten Zugangsdaten bereit. Dieses Template nutzt Shopware CLI deshalb ergänzend für Extension-Qualität und Release-Artefakte."
    echo
    echo "## Empfehlung"
    echo
    echo "Dockware bleibt primäre lokale Entwicklungsumgebung. Ein Wechsel zur Shopware-CLI-Entwicklungsumgebung ist erst nach Erfüllung der Kriterien aus der ADR zulässig."
    echo
    echo "## Wechselkriterien"
    sed -n '/^## Wechselkriterien/,$p' "${ROOT_DIR}/docs/adr/0001-dockware-as-primary-development-environment.md" 2>/dev/null || true
} > "${report}"

echo "Wrote ${report}"
