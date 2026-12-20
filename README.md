# Dotfiles

Personal configuration for Fedora and macOS. The setup links files into `$HOME` with GNU Stow and
installs the tools they need.

It manages Zsh, tmux, Ghostty, Kitty, OpenCode, pi, and shared agent skills.
Your `~/.gitconfig` is not touched.

> **Warning**
> This setup installs software and changes your home directory. Review it first. Back up files you
> need.

## Quick start

You need Bash, Git, Make, GNU Stow, and an internet connection. macOS also needs Homebrew.

```sh
git clone git@github.com:thejezzi/dotfiles.git ~/dotfiles
cd ~/dotfiles
make dry-run
make apply
```

The setup does not change your login shell. Start Zsh yourself after installation.

For Git identity, conflicts, and expected output, follow the
[installation tutorial](docs/guides/install.md).

## Common commands

| Command | Use |
| --- | --- |
| `make apply` | Link configuration and install missing tools. |
| `make dry-run` | Preview changes. |
| `make apply ARGS="--upgrade"` | Update existing tools and clean plugin clones. |
| `make test` | Run unit tests. |

See the [command reference](docs/reference/commands.md) for every option.

## Documentation

### Do a task

- [Install the dotfiles](docs/guides/install.md)
- [Edit a dotfile](docs/guides/edit-dotfiles.md)
- [Add a tool](docs/guides/add-tool.md)
- [Configure pi](docs/guides/change-pi-settings.md)
- [Set up a work machine](docs/guides/use-work-profile.md)
- [Extend the installer](docs/guides/extend-installer.md)

See [all guides](docs/README.md#guides).

### Look up facts

The [reference](docs/README.md#reference) describes commands, files, Stow, manifests, generated
configuration, tools, and tests.

## Before you commit

```sh
make scan
make test
make dry-run
markdownlint README.md docs/*.md docs/*/*.md
```

Use the [test and publish guide](docs/guides/test-and-publish.md) for the complete workflow.
