# Architecture

The template separates local infrastructure from extension code.

- Runtime: Dockware `dockware/shopware:${SHOPWARE_VERSION}`.
- Mounted code: only `custom/plugins`.
- Persistent data: Docker volume `shopware_mysql`.
- Local generated data: `var/`, ignored except `.gitkeep`.
- CLI tooling: local `tools/shopware-cli`, ignored and reproducibly installed.

This avoids committing Shopware core files and keeps version switches limited to the image tag and database state.
