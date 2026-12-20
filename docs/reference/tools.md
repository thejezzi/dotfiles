# Tool sources and limits

## Installation sources

| Area | Source | Local state |
| --- | --- | --- |
| Shared system commands | `manifest/packages.tsv` through `dnf` or `brew` | System package manager |
| macOS extras | `manifest/Brewfile.macos`, plus `Brewfile.work` for work | Homebrew |
| Runtimes and CLI tools | mise configuration in `packages/common/` | `~/.local/share/mise/` |
| Neovim | Git `stable` tag, built from source | `~/.local/bin/nvim` |
| pi | `https://pi.dev/install.sh` | `~/.pi/agent/bin/pi` |
| Oh My Zsh | GitHub clone | `~/.oh-my-zsh/` |
| Custom Zsh plugins | `manifest/zsh-plugins.tsv` | `~/.oh-my-zsh/custom/plugins/` |
| tmux plugins | `@plugin` lines in `.tmux.conf` | `~/.tmux/plugins/` |
| Nerd Font | Latest Nerd Fonts release | User font directory |
| herdr-prefix | GitHub, only when `herdr-app` exists | `~/.local/src/herdr-prefix/` |

Neovim source lives in `~/.local/src/neovim`. Its commit stamp is
`~/.local/state/dotfiles/neovim.rev`. `NVIM_PREFIX` changes only the installation prefix.

The current font is FiraCode Nerd Font. The custom Zsh plugins are zsh-autosuggestions,
fast-syntax-highlighting, fzf-tab, and zsh-defer.

## Clone upgrades

`git_sync` clones missing repositories with `--depth 1`. Normal runs keep existing clones unchanged.
`--upgrade` pulls clean clones with `--ff-only`.

Dirty clones are skipped with a warning. A failed pull also prints a warning but does not make
`git_sync` fail. An existing non-Git directory is an error.

## Manual tools

The setup only warns about missing:

- `grover`
- `claude`
- `codex`
- `cursor-agent`
- `ollama` on Linux

macOS installs Ollama through the Brewfile.

## Configuration is not installation

- Neovim is built, but this repository contains no Neovim configuration.
- OpenCode configuration is linked, but OpenCode itself is not installed.
- Ghostty is a macOS cask. The shared Fedora manifest installs neither Ghostty nor Kitty.
- NVM, envman, and moria are used only if they already exist locally.
- The setup does not change the login shell.
- The setup does not manage SSH configuration, private keys, or decrypted credentials.

Most external tools and plugins are not pinned to fixed versions. A fresh machine can therefore
receive newer code than an existing machine.

## Secret loading

`40-secrets.zsh` defines the loader. The generated `50-secrets.zsh` calls it once per GPG file in
`$HOME`. The names come from `manifest/secrets.tsv` (`gemini.gpg`, `openrouter.gpg`,
`tavily.gpg`) and from `~/.config/dotfiles/secrets.tsv`.

Decryption uses a one-second limit through `timeout`, or `gtimeout` on macOS (package `coreutils`).
Without both, `gpg` runs without a limit. Only non-empty values are exported. Without `zsh-defer`,
keys load immediately instead of after the first prompt.

Every key is exported to the whole shell, so every program you start can read it. This includes the
MCP servers that pi starts. Their package versions are therefore pinned in `templates/pi/`.

The secret scan checks common patterns. It does not prove that files are safe to publish.
