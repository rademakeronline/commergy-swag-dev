# 0001 Dockware As Primary Development Environment

## Status

Accepted.

## Context

The template must support plugin and theme development, version switching, local watchers, tests, database dumps, Xdebug and a reproducible fresh clone workflow. Dockware provides prepared Shopware images and documented extension bind-mount workflows. Shopware CLI is official and useful for extension validation/builds, while the complete `project dev` workflow must be verified per release before replacing the runtime.

## Decision

Use Dockware as the primary local development runtime. Install Shopware CLI as a pinned local tool under `tools/` and use it for extension validation, archives and maturity evaluation.

## Alternatives

- Official Shopware CLI project environment.
- DDEV.
- Native PHP/MySQL/Node installation.
- Custom Docker Compose from a plain PHP image.

## Positive Consequences

- Fast, reproducible local start.
- Minimal bind-mount surface.
- Shopware versions are switched through image tags.
- Own extensions remain portable and are not coupled to Dockware APIs.

## Negative Consequences

- Database state can still require reset between incompatible Shopware versions.
- The Shopware core is not directly editable on the host.
- Some validation/build behavior depends on the pinned Shopware CLI release.

## Risks

- Dockware image tags may lag behind Shopware releases.
- Shopware CLI command names and behavior can change.
- Watcher commands differ between Shopware minors.

## Wechselkriterien

1. `project create` funktioniert reproduzierbar und nichtinteraktiv.
2. `project dev` ist in einer stabilen Release-Version enthalten.
3. Start, Stop, Reset und Neuinstallation funktionieren reproduzierbar.
4. Plugin- und Theme-Bind-Mounts funktionieren zuverlässig.
5. Administration- und Storefront-Watcher funktionieren.
6. Xdebug ist dokumentiert und funktionsfähig.
7. Shopware-Console-Kommandos können komfortabel ausgeführt werden.
8. Datenbank-Dumps und Wiederherstellung funktionieren.
9. Shopware-Versionen können kontrolliert gewechselt werden.
10. Linux, WSL2 und die relevante CPU-Architektur funktionieren.
11. CI kann ohne interaktive Eingaben ausgeführt werden.
12. Die Lösung bietet mindestens denselben Nutzen wie das Dockware-Template.
13. Es existieren keine offenen kritischen Blocker für den vorgesehenen Workflow.
14. Ein vollständiger Smoke-Test läuft erfolgreich durch.

## Next Review

2026-09-18.
