# Shopware CLI Evaluation

- Prüfdatum: 2026-06-18T07:32:51+02:00
- Betriebssystem: Linux
- Architektur: x86_64
- Docker: 29.1.3
- Docker Compose: 5.0.1
- Shopware CLI: shopware-cli version 0.15.6
- Getestete Shopware-Version: 6.7.11.0

## Getestete Kommandos

### shopware-cli --version
Ergebnis: erfolgreich
    shopware-cli version 0.15.6

### shopware-cli --help
Ergebnis: erfolgreich
    This application contains some utilities like extension management
    
    Usage:
      shopware-cli [command]
    
    Available Commands:
      account     Manage your Shopware Account
      completion  Generate the autocompletion script for the specified shell
      extension   Shopware Extension utilities
      help        Help about any command
      project     Manage your Shopware Project
    
    Flags:
      -h, --help             help for shopware-cli
      -n, --no-interaction   do not ask any interactive questions
          --verbose          show debug output
      -v, --version          version for shopware-cli
    
    Use "shopware-cli [command] --help" for more information about a command.

### shopware-cli project --help
Ergebnis: erfolgreich
    Manage your Shopware Project
    
    Usage:
      shopware-cli project [command]
    
    Available Commands:
      admin-api        pre authenticated curl interface to the Admin API
      admin-build      Builds the Administration
      admin-watch      Starts the Shopware Admin Watcher
      autofix          Autofix a project
      ci               Build Shopware in the CI
      clear-cache      Clears the Shop cache
      config           Manage the project config
      config-schema    Print the JSON schema for the .shopware-project.yml configuration
      console          Runs the Symfony Console (bin/console) for current project
      create           Create a new Shopware 6 project
      doctor           Check your Shopware project for potential problems
      dump             Dumps the Shopware database
      extension        Manage the extensions of the Shopware shop
      fix              Fix project
      format           Format project
      generate-jwt     Generate a new JWT secret key
      image-proxy      Start a proxy server for serving images from the public folder
      storefront-build Builds the Storefront
      storefront-watch Starts the Shopware Storefront Watcher
      upgrade-check    Check that installed extensions are compatible with a future Shopware version
      validate         Validate project
      worker           Run multiple Symfony worker in background.
    
    Flags:
      -h, --help                    help for project
          --project-config string   Path to config (default ".shopware-project.yml")
    
    Global Flags:
      -n, --no-interaction   do not ask any interactive questions
          --verbose          show debug output
    
    Use "shopware-cli project [command] --help" for more information about a command.

### shopware-cli extension --help
Ergebnis: erfolgreich
    Shopware Extension utilities
    
    Usage:
      shopware-cli extension [command]
    
    Available Commands:
      admin-watch   Extremely fast ESBuild powered Shopware 6 Administration watcher
      build         Builds assets for extensions
      config-schema Print the JSON schema for the .shopware-extension.yml configuration
      fix           Fix an extension
      format        Format an extension
      get-changelog Get the changelog
      get-name      Get the name of the given extension
      get-version   Get the version of the given extension
      prepare       Install Composer dependencies of an extension and delete unnecessary files for zipping
      validate      Validate an extension
      zip           Zip an extension
    
    Flags:
      -h, --help   help for extension
    
    Global Flags:
      -n, --no-interaction   do not ask any interactive questions
          --verbose          show debug output
    
    Use "shopware-cli extension [command] --help" for more information about a command.

### shopware-cli project create --help
Ergebnis: erfolgreich
    Create a new Shopware 6 project
    
    Usage:
      shopware-cli project create [name] [version] [flags]
    
    Flags:
          --ci string               CI/CD system: none, github, gitlab
          --deployment string       Deployment method: none, deployer, platformsh, shopware-paas
          --docker                  Use Docker to run Composer instead of local installation
          --git                     Initialize a Git repository
      -h, --help                    help for create
          --no-audit                Disable composer audit blocking insecure packages
          --version string          Shopware version to install (e.g., 6.6.0.0, latest)
          --with-amqp               Include AMQP queue support (symfony/amqp-messenger)
          --with-elasticsearch      Include Elasticsearch/OpenSearch support
          --without-elasticsearch   Remove Elasticsearch from the installation (deprecated: use --with-elasticsearch)
    
    Global Flags:
      -n, --no-interaction          do not ask any interactive questions
          --project-config string   Path to config (default ".shopware-project.yml")
          --verbose                 show debug output

### shopware-cli project dev --help
Ergebnis: erfolgreich
    Manage your Shopware Project
    
    Usage:
      shopware-cli project [command]
    
    Available Commands:
      admin-api        pre authenticated curl interface to the Admin API
      admin-build      Builds the Administration
      admin-watch      Starts the Shopware Admin Watcher
      autofix          Autofix a project
      ci               Build Shopware in the CI
      clear-cache      Clears the Shop cache
      config           Manage the project config
      config-schema    Print the JSON schema for the .shopware-project.yml configuration
      console          Runs the Symfony Console (bin/console) for current project
      create           Create a new Shopware 6 project
      doctor           Check your Shopware project for potential problems
      dump             Dumps the Shopware database
      extension        Manage the extensions of the Shopware shop
      fix              Fix project
      format           Format project
      generate-jwt     Generate a new JWT secret key
      image-proxy      Start a proxy server for serving images from the public folder
      storefront-build Builds the Storefront
      storefront-watch Starts the Shopware Storefront Watcher
      upgrade-check    Check that installed extensions are compatible with a future Shopware version
      validate         Validate project
      worker           Run multiple Symfony worker in background.
    
    Flags:
      -h, --help                    help for project
          --project-config string   Path to config (default ".shopware-project.yml")
    
    Global Flags:
      -n, --no-interaction   do not ask any interactive questions
          --verbose          show debug output
    
    Use "shopware-cli project [command] --help" for more information about a command.

### shopware-cli project console --help
Ergebnis: fehlgeschlagen oder nicht vorhanden
    Usage:
      shopware-cli project console [flags]
    
    Flags:
      -h, --help   help for console
    
    Global Flags:
      -n, --no-interaction          do not ask any interactive questions
          --project-config string   Path to config (default ".shopware-project.yml")
          --verbose                 show debug output
    
    [31mFATAL[0m	cannot find Shopware project in current directory

### shopware-cli project admin-build --help
Ergebnis: erfolgreich
    Builds the Administration
    
    Usage:
      shopware-cli project admin-build [project-dir] [flags]
    
    Aliases:
      admin-build, build-admin
    
    Flags:
          --force-install-dependencies      Force install NPM dependencies
      -h, --help                            help for admin-build
          --only-custom-static-extensions   Only build extensions from custom/static-plugins directory
          --only-extensions string          Only watch the given extensions (comma separated)
          --skip-assets-install             Skips the assets installation
          --skip-extensions string          Skips the given extensions (comma separated)
    
    Global Flags:
      -n, --no-interaction          do not ask any interactive questions
          --project-config string   Path to config (default ".shopware-project.yml")
          --verbose                 show debug output

### shopware-cli project admin-watch --help
Ergebnis: erfolgreich
    Starts the Shopware Admin Watcher
    
    Usage:
      shopware-cli project admin-watch [path] [flags]
    
    Aliases:
      admin-watch, watch-admin
    
    Flags:
      -h, --help                            help for admin-watch
          --only-custom-static-extensions   Only build extensions from custom/static-plugins directory
          --only-extensions string          Only watch the given extensions (comma separated)
          --skip-extensions string          Skips the given extensions (comma separated)
    
    Global Flags:
      -n, --no-interaction          do not ask any interactive questions
          --project-config string   Path to config (default ".shopware-project.yml")
          --verbose                 show debug output

### shopware-cli project storefront-build --help
Ergebnis: erfolgreich
    Builds the Storefront
    
    Usage:
      shopware-cli project storefront-build [path] [flags]
    
    Aliases:
      storefront-build, build-storefront
    
    Flags:
          --force-install-dependencies      Force install NPM dependencies
      -h, --help                            help for storefront-build
          --only-custom-static-extensions   Only build extensions from custom/static-plugins directory
          --only-extensions string          Only watch the given extensions (comma separated)
          --skip-assets-install             Skips the assets installation
          --skip-extensions string          Skips the given extensions (comma separated)
          --skip-theme-compile              Skip theme compilation
    
    Global Flags:
      -n, --no-interaction          do not ask any interactive questions
          --project-config string   Path to config (default ".shopware-project.yml")
          --verbose                 show debug output

### shopware-cli project storefront-watch --help
Ergebnis: erfolgreich
    Starts the Shopware Storefront Watcher
    
    Usage:
      shopware-cli project storefront-watch [path] [flags]
    
    Aliases:
      storefront-watch, watch-storefront
    
    Flags:
      -h, --help                            help for storefront-watch
          --only-custom-static-extensions   Only build extensions from custom/static-plugins directory
          --only-extensions string          Only watch the given extensions (comma separated)
          --skip-extensions string          Skips the given extensions (comma separated)
    
    Global Flags:
      -n, --no-interaction          do not ask any interactive questions
          --project-config string   Path to config (default ".shopware-project.yml")
          --verbose                 show debug output

## Bewertung

Stabil nutzbar sind die eigenständigen CLI-Funktionen wie Versionsausgabe, Help, Extension-Validierung und Extension-Build/Zip, sofern sie in der installierten Release-Version vorhanden sind.

Die vollständige Entwicklungssteuerung über project dev wird nur empfohlen, wenn die oben gelisteten project-Kommandos in einer stabilen Release-Version vorhanden sind und ein nichtinteraktiver, reproduzierbarer Docker-Workflow erfolgreich getestet wurde.

## Vergleich mit Dockware

Dockware stellt aktuell eine sofort lauffähige Shopware-Installation mit MySQL, Mailcatcher, Adminer, Watchern und bekannten Zugangsdaten bereit. Dieses Template nutzt Shopware CLI deshalb ergänzend für Extension-Qualität und Release-Artefakte.

## Empfehlung

Dockware bleibt primäre lokale Entwicklungsumgebung. Ein Wechsel zur Shopware-CLI-Entwicklungsumgebung ist erst nach Erfüllung der Kriterien aus der ADR zulässig.

## Wechselkriterien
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
