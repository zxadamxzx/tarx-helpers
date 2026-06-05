# tarx-helpers

Create and extract tar archives with a guard against absolute and
parent-traversal member paths. The entry point is `bin/tarx` and defaults
live in `config/tarx.toml`.

```sh
bin/tarx create backup.tar.gz ./src
bin/tarx extract backup.tar.gz ./restore
bin/tarx check backup.tar.gz
```

Symlinks inside an archive are not resolved; only member names are checked.
Run `bash tests/run_tests.sh` for the test suite.
