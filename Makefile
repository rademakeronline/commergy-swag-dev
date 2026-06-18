SHELL := /usr/bin/env bash
.DEFAULT_GOAL := help

COMPOSE := docker compose
SERVICE := shopware

.PHONY: help doctor init up down stop restart pull status ps logs shell console cache-clear plugin-refresh plugin-list plugin-install plugin-activate plugin-deactivate plugin-uninstall plugin-create theme-create theme-refresh theme-compile storefront-build storefront-watch admin-build admin-watch test test-plugin validate extension-build db-dump db-restore ide-sync version-check version-switch shopware-cli-install shopware-cli-check shopware-cli-evaluate smoke-test reset destroy

help: ## Show this help.
	@awk 'BEGIN {FS = ":.*## "; printf "Targets:\n"} /^[a-zA-Z0-9_-]+:.*## / {printf "  %-24s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

doctor: ## Check local prerequisites and configured versions.
	@scripts/doctor.sh

init: ## Initialize a fresh clone, start Shopware, refresh extensions and run a smoke check.
	@scripts/init.sh

up: ## Start the Dockware environment.
	@$(COMPOSE) up -d

down: ## Stop and remove containers, keep volumes.
	@$(COMPOSE) down

stop: ## Stop containers, keep them created.
	@$(COMPOSE) stop

restart: ## Restart containers.
	@$(COMPOSE) restart

pull: ## Pull the pinned Dockware image.
	@$(COMPOSE) pull

status ps: ## Show compose service status.
	@$(COMPOSE) ps

logs: ## Follow Shopware container logs.
	@$(COMPOSE) logs -f $(SERVICE)

shell: ## Open a shell in the Shopware container.
	@$(COMPOSE) exec $(SERVICE) bash

console: ## Run bin/console CMD="...".
	@test -n "$(CMD)" || { echo 'Usage: make console CMD="plugin:list"'; exit 2; }
	@$(COMPOSE) exec -T $(SERVICE) bash -lc 'cd /var/www/html && bin/console $(CMD)'

cache-clear: ## Clear Shopware cache.
	@$(COMPOSE) exec -T $(SERVICE) bash -lc 'cd /var/www/html && bin/console cache:clear'

plugin-refresh: ## Refresh plugins.
	@$(COMPOSE) exec -T $(SERVICE) bash -lc 'cd /var/www/html && bin/console plugin:refresh'

plugin-list: ## List plugins.
	@$(COMPOSE) exec -T $(SERVICE) bash -lc 'cd /var/www/html && bin/console plugin:list'

plugin-install: ## Install plugin NAME=PluginName.
	@test -n "$(NAME)" || { echo "Usage: make plugin-install NAME=AcmeExamplePlugin"; exit 2; }
	@$(COMPOSE) exec -T $(SERVICE) bash -lc 'cd /var/www/html && bin/console plugin:install $(NAME)'

plugin-activate: ## Activate plugin NAME=PluginName.
	@test -n "$(NAME)" || { echo "Usage: make plugin-activate NAME=AcmeExamplePlugin"; exit 2; }
	@$(COMPOSE) exec -T $(SERVICE) bash -lc 'cd /var/www/html && bin/console plugin:activate $(NAME)'

plugin-deactivate: ## Deactivate plugin NAME=PluginName.
	@test -n "$(NAME)" || { echo "Usage: make plugin-deactivate NAME=AcmeExamplePlugin"; exit 2; }
	@$(COMPOSE) exec -T $(SERVICE) bash -lc 'cd /var/www/html && bin/console plugin:deactivate $(NAME)'

plugin-uninstall: ## Uninstall plugin NAME=PluginName.
	@test -n "$(NAME)" || { echo "Usage: make plugin-uninstall NAME=AcmeExamplePlugin"; exit 2; }
	@$(COMPOSE) exec -T $(SERVICE) bash -lc 'cd /var/www/html && bin/console plugin:uninstall $(NAME)'

plugin-create: ## Create plugin NAME=AcmeExamplePlugin VENDOR=Acme.
	@scripts/create-plugin.sh "$(NAME)" "$(VENDOR)"

theme-create: ## Create theme NAME=AcmeExampleTheme VENDOR=Acme.
	@scripts/create-theme.sh "$(NAME)" "$(VENDOR)"

theme-refresh: ## Refresh themes.
	@$(COMPOSE) exec -T $(SERVICE) bash -lc 'cd /var/www/html && bin/console theme:refresh'

theme-compile: ## Compile themes.
	@$(COMPOSE) exec -T $(SERVICE) bash -lc 'cd /var/www/html && bin/console theme:compile'

storefront-build: ## Build storefront assets.
	@$(COMPOSE) exec -T $(SERVICE) bash -lc 'cd /var/www/html && composer build:storefront || bin/build-storefront.sh'

storefront-watch: ## Start storefront watcher/dev-server in the container.
	@$(COMPOSE) exec $(SERVICE) bash -lc 'cd /var/www && make watch-storefront'

admin-build: ## Build administration assets.
	@$(COMPOSE) exec -T $(SERVICE) bash -lc 'cd /var/www/html && composer build:admin || bin/build-administration.sh'

admin-watch: ## Start administration watcher in the container.
	@$(COMPOSE) exec $(SERVICE) bash -lc 'cd /var/www && make watch-admin'

test: ## Run PHPUnit for all custom plugins that contain phpunit.xml.dist.
	@scripts/test-extensions.sh

test-plugin: ## Run PHPUnit for one plugin NAME=PluginName.
	@test -n "$(NAME)" || { echo "Usage: make test-plugin NAME=AcmeExamplePlugin"; exit 2; }
	@scripts/test-extensions.sh "$(NAME)"

validate: ## Validate all local extensions.
	@scripts/validate-extensions.sh

extension-build: ## Build release archives for all local extensions.
	@BUILD_ONLY=1 scripts/validate-extensions.sh

db-dump: ## Dump the Dockware database to var/dumps.
	@scripts/db-dump.sh

db-restore: ## Restore a SQL dump FILE=var/dumps/example.sql.
	@test -n "$(FILE)" || { echo "Usage: make db-restore FILE=var/dumps/example.sql"; exit 2; }
	@scripts/db-restore.sh "$(FILE)"

ide-sync: ## Copy Shopware sources from the container to var/shopware-source.
	@scripts/sync-ide-sources.sh

version-check: ## Check configured Dockware image manifest.
	@. ./.env 2>/dev/null || . ./.env.example; docker manifest inspect "$${DOCKWARE_IMAGE}:$${SHOPWARE_VERSION}" >/dev/null && echo "$${DOCKWARE_IMAGE}:$${SHOPWARE_VERSION} is available"

version-switch: ## Update .env to VERSION=x.y.z and pull the image.
	@test -n "$(VERSION)" || { echo "Usage: make version-switch VERSION=6.7.11.0"; exit 2; }
	@scripts/switch-version.sh "$(VERSION)"

shopware-cli-install: ## Install pinned Shopware CLI to tools/.
	@scripts/install-shopware-cli.sh

shopware-cli-check: ## Print Shopware CLI version and help.
	@tools/shopware-cli --version && tools/shopware-cli --help >/dev/null

shopware-cli-evaluate: ## Evaluate Shopware CLI maturity and write docs/shopware-cli-evaluation.md.
	@scripts/evaluate-shopware-cli.sh

smoke-test: ## Run the automated smoke test.
	@scripts/smoke-test.sh

reset: ## Reset container state without deleting database volume.
	@scripts/reset.sh

destroy: ## Remove containers and volumes. Requires CONFIRM=yes.
	@test "$(CONFIRM)" = "yes" || { echo "Refusing to destroy data. Run: make destroy CONFIRM=yes"; exit 2; }
	@$(COMPOSE) down -v --remove-orphans
