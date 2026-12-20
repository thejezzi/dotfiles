# Add a tool

Choose the source first. Then add one entry and test the command.

| Tool type | Location |
| --- | --- |
| Shared Fedora/macOS package | `manifest/packages.tsv` |
| Runtime or CLI supported by mise | `packages/common/.config/mise/conf.d/10-dotfiles.toml` |
| Extra macOS formula or app | `manifest/Brewfile.macos` |
| Other source | [Extend the installer](extend-installer.md) |

## Example A: add ShellCheck as a system package

ShellCheck has the same package name on Fedora and Homebrew.

Add a row with literal tabs:

```sh
printf 'shellcheck\tshellcheck\tshellcheck\n' >> manifest/packages.tsv
```

The columns are command, Fedora package, and macOS package. Use `-` when one platform needs no
package.

Check and install:

```sh
make test
make dry-run
make apply
shellcheck --version
```

The last command prints the installed version.

## Example B: add Prettier with mise

Open the shared mise file:

```sh
$EDITOR packages/common/.config/mise/conf.d/10-dotfiles.toml
```

Add this entry below `[tools]`:

```toml
"npm:prettier" = "latest"
```

Install and test:

```sh
make dry-run
make apply
zsh -ic 'prettier --version'
```

Use a fixed version when every machine must use the same release.

For a version needed only on this machine, keep it outside the repository. This example pins Node.js
22 locally:

```sh
mise use -g node@22
```

## Example C: add a macOS application

Add a cask to `manifest/Brewfile.macos`:

```ruby
cask "rectangle"
```

On macOS, run:

```sh
make dry-run
make apply
brew list --cask rectangle
```

Use `brew "name"` for a formula and `cask "name"` for an application. Put apps that only a work
machine needs into `manifest/Brewfile.work` instead.

## Important

- Check package names before adding them.
- Do not add the same installation in two places.
- Add commands required by a plugin too.
- A dry run cannot install a tool needed to complete that same preview.

See [Manifest formats](../reference/manifests.md) for every column.
