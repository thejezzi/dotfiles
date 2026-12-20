# Commands and environment variables

Run commands from the repository root.

## Make targets

| Command | Runs | Needs |
| --- | --- | --- |
| `make apply` | `./apply.sh` | Supported OS and internet |
| `make dry-run` | `./apply.sh --dry-run` | GNU Stow for the link preview |
| `make test` | `bats lib.bats` | Bats |
| `make test-container` | Fedora smoke test in Podman | Podman and internet |
| `make scan` | `./scripts/secret-scan.sh` | Git and grep |

`ARGS` adds script options:

```sh
make apply ARGS="--profile work --yes"
make dry-run ARGS="--force"
```

## Script options

| Option | Effect |
| --- | --- |
| `-n`, `--dry-run` | Check and print planned changes. Do not intentionally change files. |
| `-f`, `--force` | Back up and replace regular files that block Stow. |
| `-u`, `--upgrade` | Update clean clones and mise tools. Rebuild Neovim if its tag changed. |
| `-y`, `--yes` | Add `-y` to `dnf install`. |
| `--profile NAME` | Select `personal` or `work`. A normal run saves the choice. |
| `-h`, `--help` | Print usage. |

An unknown option or missing profile name exits with status 2. A failed setup step normally exits
with status 1 after the remaining steps ran. A Stow conflict stops a normal run immediately.

## Environment variables

| Variable | Meaning | Default |
| --- | --- | --- |
| `DOTFILES_PROFILE` | Overrides the saved profile for one invocation. | Unset |
| `DOTFILES_ASSUME_YES` | Adds `-y` to Fedora package installation. | Set by `--yes` |
| `NVIM_REF` | Neovim tag to build. | `stable` |
| `NVIM_PREFIX` | Neovim installation prefix. | `$HOME/.local` |
| `HERDR_APP_HOME` | herdr-app configuration directory. | `$HOME/.config/herdr-app` |
| `TMUX_SESSIONIZER_PATHS` | Space-separated project roots. | Set in `.zshrc` |
| `WORKDIR` | Repository root used by sourced modules. | Auto-detected |

`DRY_RUN` is internal. Use `./apply.sh --dry-run` instead of setting it yourself.

## Useful checks

```sh
readlink ~/.zshrc
command -v stow
zsh -ic exit
jq empty templates/pi/*.json
```

`readlink` shows where a linked file lives. The other commands check Stow, Zsh startup, and JSON
syntax.
