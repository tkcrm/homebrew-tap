# tkcrm Homebrew tap

Formulae for tkcrm tools. Each formula builds from the release's source
tarball, and pre-built bottles are published for macOS 15 and newer on Apple
Silicon and for Linux x86_64; other platforms build from source, which needs only the Go
toolchain that Homebrew installs on its own.

## Install

```bash
brew trust --tap tkcrm/tap
brew install tkcrm/tap/pgxgen
```

Upgrade with `brew upgrade pgxgen`.

| Formula | Description |
| --- | --- |
| [pgxgen](https://github.com/tkcrm/pgxgen) | Generate Go models and CRUD SQL from PostgreSQL, MySQL and SQLite schemas |

## How a release reaches the tap

1. A `v*` tag in [tkcrm/pgxgen](https://github.com/tkcrm/pgxgen) publishes the
   GitHub release and opens a pull request here from a `bump/pgxgen-<version>`
   branch with the new source `url` and `sha256`.
2. **brew test-bot** (`.github/workflows/tests.yml`) builds and tests the
   formula and builds the bottles.
3. When it passes, **brew pr-pull** (`.github/workflows/publish.yml`) uploads
   the bottles to a `pgxgen-<version>` release of this repository, adds the
   `bottle do` block to the formula and pushes to `master`.

A pull request from any other branch is tested the same way, but its bottles
are published only by running **brew pr-pull** by hand with its number.
