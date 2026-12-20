# Set up a work machine

You will save the work profile and add a non-secret work-only file.

## 1. Select the work profile

```sh
make dry-run ARGS="--profile work"
make apply ARGS="--profile work"
```

Check the saved value:

```sh
cat ~/.config/dotfiles/profile
```

Expected output:

```text
work
```

A dry run previews the profile without saving it. A normal run saves it outside the repository.

## 2. Add a work file

`packages/work/` already links `.config/zsh/conf.d/60-work.zsh` (`killforti` and the work project
path). Add more files next to it:

```sh
mkdir -p packages/work/.config/example
$EDITOR packages/work/.config/example/config.toml
```

Add a non-secret test value:

```toml
environment = "work"
```

Apply and check:

```sh
make dry-run ARGS="--profile work"
make apply ARGS="--profile work"
readlink ~/.config/example/config.toml
```

The output must point to `packages/work/.config/example/config.toml`.

The personal profile does not link this package. The work JSON layers and, on macOS,
`manifest/Brewfile.work` are also work-only.

## Important

Do not commit credentials, private keys, or private host names. Check new work files with:

```sh
git status --short
make scan
```

To return to the personal profile:

```sh
make apply ARGS="--profile personal"
```

See [Stow packages and conflict rules](../reference/stow.md#profiles) for profile selection.
