# Fix a Stow conflict

A regular file in `$HOME` can block a new link. Keep your data before you replace anything.

The examples use `~/.zshrc`. Replace it with the path reported by your run.

## Option A: move the file yourself

Inspect the file, then move it aside:

```sh
$EDITOR ~/.zshrc
mv -n ~/.zshrc ~/.zshrc.before-dotfiles
make dry-run
make apply
```

Check that your shell works before you delete the backup.

## Option B: let the setup make a backup

After inspecting the conflict, run:

```sh
make apply ARGS="--force"
```

The setup copies the file to `~/.zshrc.pre-dotfiles`, removes the original, and creates the link.

Check existing `.pre-dotfiles` files first. Another forced run reuses the same backup name.

## Restore the example file

Only do this when you really want your old file back. Check that `.zshrc` is a link and that the
backup is the file you want:

```sh
readlink ~/.zshrc
$EDITOR ~/.zshrc.pre-dotfiles
```

Then replace the link:

```sh
rm ~/.zshrc
mv ~/.zshrc.pre-dotfiles ~/.zshrc
```

There is no full uninstall command. Other installed tools and links stay in place.

See [Stow conflict rules](../reference/stow.md#conflicts).
