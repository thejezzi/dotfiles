# Tests and checks

## Unit tests

`make test` runs `bats lib.bats`.

Each test gets a temporary `$HOME`. Stub commands replace package managers, downloads, and other
external programs. The suite needs no real credentials and normally needs no network or sudo.

Tests that depend on the operating system set it themselves (`uname` and `is_fedora` stubs), so
the suite also passes on macOS.

Covered areas include Stow, profiles, generated files, JSON merging, packages, plugins, fonts,
Neovim, mise, pi, dry runs, manifest syntax, and the secret scan.

## Fedora smoke test

`make test-container` builds `tests/Containerfile` and runs `tests/smoke.sh`.

The smoke test:

1. Applies the work profile on a minimal Fedora system.
2. Applies the saved profile again.
3. Checks both exit codes.
4. Checks that the second run does no unnecessary work.
5. Checks links, tools, plugins, fonts, Neovim, pi, JSON, and Zsh startup.

The test installs real software and builds Neovim. It needs Podman and internet access. Upstream
changes can break it.

The image defaults to Fedora 44 because the prebuilt shellfirm binary needs OpenSSL 3. The
`FEDORA` build argument can select another release.

## macOS smoke test

`.github/workflows/macos-smoke.yml` runs unit tests and the smoke script on `macos-latest`.

It starts manually in GitHub Actions or after a push to `macos-smoke`. It does not run on ordinary
pull requests.

## Secret scan

`make scan` checks tracked and untracked files that are not ignored. It prints the file, line, and
rule name without printing the match.

Documentation, images, fonts, lock files, and the scanner itself are excluded. Review those files
manually.

## Markdown

`.markdownlint.json` enables the default rules and a 100-character limit for normal lines. Tables
and code blocks are exempt from that limit.

Check all documentation with:

```sh
markdownlint README.md docs/*.md docs/*/*.md
```

The mise configuration supplies `markdownlint-cli`.
