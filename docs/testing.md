# Testing

Run all extension tests:

```bash
make test
```

Run one extension:

```bash
make test-plugin NAME=AcmeExamplePlugin
```

The smoke test starts the container, checks Shopware reachability, runs console checks, creates temporary sample extensions and validates build workflows:

```bash
make smoke-test
```
