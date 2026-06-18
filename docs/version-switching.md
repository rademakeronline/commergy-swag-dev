# Version Switching

Versions are pinned in `.env.example` and locally overridden in `.env`.

```bash
make version-check
make version-switch VERSION=6.7.11.0
make down
make up
```

`version-switch` checks the Docker manifest first. Use `make destroy CONFIRM=yes` if the database must be rebuilt for a different Shopware version.
