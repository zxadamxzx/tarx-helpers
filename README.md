# tarx-helpers

Small tar helpers with a guard against unsafe member paths.
The entry point is `bin/tarx` and defaults live in `config/tarx.toml`.

```sh
bin/tarx create backup.tar.gz ./src
bin/tarx extract backup.tar.gz ./restore
```
