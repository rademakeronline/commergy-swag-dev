# Debugging

Set `XDEBUG_ENABLED=1` in `.env` and restart:

```bash
make restart
```

Listen on port `9003`. Use these path mappings:

- Container: `/var/www/html/custom/plugins`
- Host: `./custom/plugins`

On Linux, Compose maps `host.docker.internal` through `host-gateway`. If connections do not arrive, verify the IDE listener, firewall, port and the effective Xdebug config in the container.
