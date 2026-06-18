#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"
load_env
compose down --remove-orphans
compose up -d
"${SCRIPT_DIR}/wait-for-shopware.sh" 240
shopware_exec 'bin/console plugin:refresh && bin/console cache:clear'
echo "Reset completed. Database volume was kept."
