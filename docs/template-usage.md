# Template Usage

This repository is meant to be maintained as a reusable template. Real plugin and theme projects should be created from it and versioned independently.

## Publish As A GitHub Template

1. Create an empty GitHub repository, for example `shopware-extension-dev-template`.
2. Add it as remote and push:

```bash
git remote add origin git@github.com:<org>/shopware-extension-dev-template.git
git push -u origin main
```

3. In GitHub, open repository settings and enable `Template repository`.
4. Keep template changes in this repository focused on shared infrastructure, scripts, docs and extension scaffolding.

Do not push `.env`, `tools/shopware-cli`, Docker volumes, generated ZIP archives, reports or IDE source mirrors. They are intentionally ignored.

## Create A Project From The Template

Use GitHub's `Use this template` action, or clone a newly created repository:

```bash
git clone git@github.com:<org>/<project-repository>.git
cd <project-repository>
cp .env.example .env
make doctor
make init
```

Then create project-specific extensions:

```bash
make plugin-create NAME=AcmeExamplePlugin VENDOR=Acme
make theme-create NAME=AcmeExampleTheme VENDOR=Acme
```

Commit generated project extensions in the project repository, not in the shared template repository.

## Template Maintenance Workflow

Before publishing template changes:

```bash
make doctor
make smoke-test
make validate
git diff --check
git status --short
```

Use tags for template versions:

```bash
git tag v0.1.0
git push origin main --tags
```

Projects created from the template do not automatically inherit later template changes. For important template updates, either document manual migration steps or add the template repository as an upstream remote in the project and cherry-pick focused commits.

## Parallel Local Projects

Every project has its own `.env`. To run multiple projects at once, set a unique `COMPOSE_PROJECT_NAME` and unique host ports.

Example project A:

```dotenv
COMPOSE_PROJECT_NAME=shopware-client-a
HTTP_PORT=8080
HTTPS_PORT=8443
DB_PORT=3307
SSH_PORT=2222
MAILCATCHER_PORT=1080
ADMINER_PORT=18081
PIMPMYLOG_PORT=18082
ADMIN_WATCH_PORT=5173
STOREFRONT_WATCH_PORT=9998
STOREFRONT_HMR_PORT=9999
```

Example project B:

```dotenv
COMPOSE_PROJECT_NAME=shopware-client-b
HTTP_PORT=8090
HTTPS_PORT=8453
DB_PORT=3317
SSH_PORT=2232
MAILCATCHER_PORT=1090
ADMINER_PORT=18091
PIMPMYLOG_PORT=18092
ADMIN_WATCH_PORT=5183
STOREFRONT_WATCH_PORT=10008
STOREFRONT_HMR_PORT=10009
```

Docker volumes are scoped by `COMPOSE_PROJECT_NAME`, so database state is independent per project.

## Versioning Per Project

Each project pins its own Shopware and CLI versions in `.env`:

```dotenv
SHOPWARE_VERSION=6.7.11.0
SHOPWARE_CLI_VERSION=0.15.6
```

Switch versions in a project only after checking the Dockware image tag:

```bash
make version-check
make version-switch VERSION=6.7.11.0
```

For minor-version changes, prefer a clean database reset:

```bash
make destroy CONFIRM=yes
make init
```

## What Belongs Where

Template repository:

- Docker Compose setup
- Makefile targets
- Shared scripts
- Documentation
- Plugin and theme templates
- CI workflow

Project repository:

- Real plugins and themes under `custom/plugins`
- Project-specific docs
- Project-specific version pins
- Project-specific CI additions
- Fixtures or test data that are safe to commit

Ignored local state:

- `.env`
- `tools/shopware-cli`
- `var/artifacts/`
- `var/reports/`
- `var/shopware-source/`
- Docker containers and volumes
