# Manifest formats

Manifests keep lists out of the Bash installers. They are read by modules in `lib/`.

| File | Used by | Purpose |
| --- | --- | --- |
| `manifest/packages.tsv` | `lib/pkg.sh` | Shared system packages |
| `manifest/Brewfile.macos` | `lib/pkg.sh` | Extra macOS formulas and casks |
| `manifest/Brewfile.work` | `lib/pkg.sh` | macOS apps for the work profile only |
| `manifest/zsh-plugins.tsv` | `lib/shell.sh` | Custom Oh My Zsh plugins |
| `manifest/fonts.tsv` | `lib/fonts.sh` | Nerd Font archives and detection |
| `manifest/secrets.tsv` | `lib/render.sh` | Shared API keys: variable and GPG file name |
| `~/.config/dotfiles/secrets.tsv` | `lib/render.sh` | Keys of this machine. Not in the repository. |

## TSV files

TSV means tab-separated values. Use one literal tab between columns. Empty lines and lines starting
with `#` are ignored.

### System packages

```text
command<TAB>Fedora package<TAB>macOS package
```

The first column is an executable checked with `command -v`. Use `-` if a platform needs no package.

### Zsh plugins

```text
plugin directory name<TAB>Git URL
```

The directory is created below `~/.oh-my-zsh/custom/plugins/`. The shared `.zshrc` must also enable
or source the plugin.

### Fonts

```text
archive name<TAB>font family<TAB>macOS proof file
```

The archive name excludes `.tar.xz`. Linux detects the family with `fc-list`. macOS checks for the
proof file in the user or system font directory.

### Secrets

```text
environment variable<TAB>GPG file name in $HOME
```

Both secret files use this format. Only names are stored. Never store a decrypted value or private
key. A missing GPG file is skipped.

## Brewfile

Use standard Homebrew bundle syntax:

```ruby
brew "formula-name"
cask "application-name"
```

The Brewfiles run only on macOS. `Brewfile.work` is added for the work profile.
`brew bundle check` detects missing entries.

## Validation

The unit tests check required TSV columns. They do not verify that a remote package, plugin, font,
or GPG file exists.
