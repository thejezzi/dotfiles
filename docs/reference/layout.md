# Repository layout and modules

## Top level

| Path | Purpose |
| --- | --- |
| `apply.sh` | Parses options and calls setup steps in order. |
| `lib.sh` | Shared helpers, platform checks, and Stow handling. |
| `lib/` | One Bash module per setup area. |
| `lib.bats` | Unit tests. |
| `Makefile` | Short commands for setup and tests. |
| `manifest/` | Package, plugin, font, and secret lists. |
| `packages/` | Files linked into `$HOME` by Stow. |
| `templates/pi/` | JSON layers for pi settings and MCP servers. |
| `scripts/` | Secret scanner. |
| `tests/` | Fedora container and smoke test. |
| `.github/workflows/` | macOS smoke test. |

`.containerignore` excludes `.git/` and `docs/` from container builds. `.markdownlint.json` sets the
Markdown rules.

## Stow packages

| Package | Contents |
| --- | --- |
| `packages/common/` | Zsh, tmux, mise, Ghostty, Kitty, OpenCode, and `tmux-sessionizer`. |
| `packages/macos/` | macOS Zsh helpers and Ghostty keys. |
| `packages/pi/` | pi keybindings and agent modes. |
| `packages/agents/` | Shared skills below `~/.agents/skills/`. |
| `packages/work/` | Work-only Zsh fragment (`killforti`, project path) and other non-secret work files. |

Package paths mirror `$HOME`. For example,
`packages/common/.tmux.conf` becomes `~/.tmux.conf`.

See [Stow packages and conflict rules](stow.md) for package selection.

## Setup modules

`lib.sh` sources every `lib/*.sh` file. This loads functions; it does not run them. `apply.sh` calls
the setup functions explicitly.

| Module | Main functions |
| --- | --- |
| `lib/profile.sh` | `get_profile`, `set_profile`, `os_name` |
| `lib/dryrun.sh` | `is_dry_run`, `mutate` |
| `lib/pkg.sh` | System packages, `ask`, and the macOS Brewfiles |
| `lib/stow.sh` | Package selection, conflict check, and links |
| `lib/vcs.sh` | `git_sync` for clones and clean upgrades |
| `lib/mise.sh` | mise installation and missing tools |
| `lib/nvim.sh` | Neovim source build and commit stamp |
| `lib/fonts.sh` | Nerd Font detection and installation |
| `lib/shell.sh` | Oh My Zsh, Zsh plugins, TPM, and tmux plugins |
| `lib/agents.sh` | pi, herdr-prefix, and manual-tool warnings |
| `lib/render.sh` | API-key loaders and the pi/MCP JSON files |

## Setup order

`apply.sh` runs these areas in order:

1. Stow conflict check (read-only)
2. System packages
3. Stow links
4. Generated files (secret loaders, pi and MCP JSON)
5. mise tools
6. Neovim
7. pi
8. Zsh plugins
9. tmux plugins
10. Fonts
11. herdr-prefix
12. macOS Brewfiles
13. Manual-tool warnings

The order matters. For example, Stow supplies the mise configuration before mise installs tools.
Node.js from mise must exist before pi can be installed.
