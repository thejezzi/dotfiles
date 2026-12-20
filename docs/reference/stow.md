# Stow packages and conflict rules

## Package order

| Order | Package | Selected when |
| --- | --- | --- |
| 1 | `common` | Always |
| 2 | `pi` | Always |
| 3 | `agents` | Always |
| 4 | `macos` | `uname -s` returns `Darwin` |
| 5 | `work` | Profile is `work` and the directory exists |

There is no Linux-only Stow package. Linux-specific pi layers use the name `linux`.

## Link behavior

Normal runs use:

```sh
stow --restow --no-folding
```

- `--restow` reapplies the current package contents.
- `--no-folding` links individual files and keeps directories in `$HOME` real.

A new file created directly inside `~/.config/ghostty/` is therefore not automatically tracked. Add
it below the matching package directory first.

Dry runs use `--simulate --verbose`. GNU Stow must already be installed for the preview.

## Conflicts

Before Stow runs, `migrate_stow_links` checks every target in the selected packages.

| Target | Behavior |
| --- | --- |
| Missing | Stow creates a link. |
| Correct link | Kept. |
| Dangling link | Removed through `mutate`. |
| Identical copy of the package file | Replaced. Nothing is lost, so no `--force` is needed. |
| Different file, or a link that points elsewhere | Blocks the run unless `--force` is set. |
| Blocking file with `--force` | Copied to `<file>.pre-dotfiles`, then removed. |

The check runs first and changes nothing. A conflict stops a normal run before any package is
installed. If `stow` itself fails later, the run stops too.

An existing backup is never overwritten. A second backup gets a timestamp:
`<file>.pre-dotfiles.20250101120000`.

After a file is renamed or removed from a package, check its old target on each machine. There is no
general uninstall or rollback command.

## Profiles

Profile selection uses the first available source:

1. `DOTFILES_PROFILE`
2. `~/.config/dotfiles/profile`
3. `personal`

`--profile work` saves the profile during a normal run. A dry run does not save it.

The work profile selects the optional work package, work JSON layers, and work secret loaders.
