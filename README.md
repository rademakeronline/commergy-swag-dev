# Shopware 6 Extension Development Template

Template for developing and testing Shopware 6 plugins and themes. It is a local development setup, not a production environment.

## Architecture

Dockware is the primary runtime. Only `./custom/plugins` is bind-mounted into `/var/www/html/custom/plugins`; the Shopware core stays inside the pinned image. A local source mirror for IDE completion can be created with `make ide-sync`.

## Why Dockware

Dockware provides a prepared Shopware installation, MySQL, Mailcatcher, Adminer, logs and watcher helpers. The official Shopware CLI is integrated for stable extension workflows, but it does not replace Dockware automatically.

## Shopware CLI Role

The pinned Shopware CLI is installed into `tools/` by `make shopware-cli-install`. It is used for extension validation and archive builds. `make shopware-cli-evaluate` writes a maturity report to `docs/shopware-cli-evaluation.md`.

## Requirements

Git, Docker Engine/Desktop, Docker Compose v2, Make, curl, tar and unzip. Local PHP, Composer and Node.js are not required for the Dockware workflow, except optional host-side validation.

## Quickstart

```bash
git clone <repository-url>
cd <repository>
cp .env.example .env
make doctor
make init
```

## URLs And Credentials

Defaults from Dockware:

- Storefront: `http://localhost:8080`
- Administration: `http://localhost:8080/admin`
- Admin login: `admin` / `shopware`
- Mailcatcher: `http://localhost:1080`
- Adminer: `http://localhost:18081`
- MySQL: `127.0.0.1:3307`, user `root`, password `root`
- SSH/SFTP: `dockware@127.0.0.1:2222`, password `dockware`

## Directory Structure

Own extensions live in `custom/plugins`. Generated reports, dumps, build artifacts and IDE source mirrors are below `var/` and ignored by Git.

## Plugin Create, Install And Test

```bash
make plugin-create NAME=AcmeExamplePlugin VENDOR=Acme
make plugin-refresh
make plugin-install NAME=AcmeExamplePlugin
make plugin-activate NAME=AcmeExamplePlugin
make test-plugin NAME=AcmeExamplePlugin
```

## Theme Create, Install And Compile

```bash
make theme-create NAME=AcmeExampleTheme VENDOR=Acme
make plugin-refresh
make plugin-install NAME=AcmeExampleTheme
make plugin-activate NAME=AcmeExampleTheme
make theme-refresh
make theme-compile
```

Assign themes in Administration under sales channel theme settings, or inspect available commands with `make console CMD="list theme"`.

## Watchers And Builds

```bash
make storefront-build
make storefront-watch
make admin-build
make admin-watch
```

Dockware watcher ports are exposed through `.env`: Administration `5173`, storefront `9998` and HMR `9999`.

## PHPUnit

```bash
make test
make test-plugin NAME=AcmeExamplePlugin
```

Tests run in the Shopware container and install plugin-local Composer dev dependencies where needed.

## Validate And Build Extensions

```bash
make shopware-cli-install
make validate
make extension-build
```

Artifacts are written to `var/artifacts/` and reports to `var/reports/`.

## Version Switching

Change versions only to a Dockware tag confirmed by `docker manifest inspect`.

```bash
make version-switch VERSION=6.7.11.0
make down
make up
```

For a clean database volume:

```bash
make destroy CONFIRM=yes
make init
```

## Database Dumps

```bash
make db-dump
make db-restore FILE=var/dumps/example.sql
```

`reset` restarts the environment and keeps the volume. `destroy CONFIRM=yes` removes containers and volumes.

## IDE Source Sync

```bash
make ide-sync
```

Configure PhpStorm or VS Code to use `var/shopware-source` as read-only library source. Map `/var/www/html/custom/plugins` to `./custom/plugins` for debugging.

## Xdebug

Set `XDEBUG_ENABLED=1` in `.env`, restart with `make restart`, and listen on port `9003`. The Compose file adds `host.docker.internal:host-gateway` for Linux. PhpStorm server path mapping: `/var/www/html/custom/plugins` to `<repo>/custom/plugins`.

## Git Workflow

Commit template, scripts and docs. Do not commit `.env`, dumps, artifacts, `tools/shopware-cli`, source mirrors, vendors or node modules.

## CI

`.github/workflows/extension-quality.yml` mirrors local validation: shell checks where available, YAML parse, Shopware CLI install, extension validation and archive build.

## Known Limits

The setup targets local development and test workflows. It does not manage production secrets, deployments, high availability, external services or Shopware account/store publishing.

## Later Migration To Shopware CLI

No automatic migration is performed. See `docs/adr/0001-dockware-as-primary-development-environment.md` and `docs/shopware-cli-evaluation.md`.

## Troubleshooting

Run `make doctor` first. On WSL2 keep the repository in the Linux filesystem, not under `/mnt/c`. If ports are busy, edit `.env`. If the browser rejects HTTPS, use HTTP or trust the local certificate manually.

## Relevant Sources

- Dockware docs: https://docs.dockware.io/
- Dockware image tags: https://hub.docker.com/r/dockware/shopware
- Shopware CLI docs: https://developer.shopware.com/docs/products/tools/cli/
- Shopware releases: https://github.com/shopware/shopware/releases
- Docker Compose docs: https://docs.docker.com/compose/
