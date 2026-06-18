# Development

Use the Makefile as the main interface:

```bash
make up
make shell
make console CMD="plugin:list"
make plugin-create NAME=AcmeExamplePlugin VENDOR=Acme
make theme-create NAME=AcmeExampleTheme VENDOR=Acme
```

All Shopware commands run inside the container at `/var/www/html`.

Only `custom/plugins` is mounted. Use `make ide-sync` when the IDE needs Shopware core symbols.
