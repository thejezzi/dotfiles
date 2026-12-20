# Edit a dotfile

You will add a small Zsh fragment, link it, and run its alias. The same path rule works for other
configuration files.

## 1. Create the file

A package path mirrors the path below `$HOME`.

Create a shared Zsh fragment:

```sh
mkdir -p packages/common/.config/zsh/conf.d
$EDITOR packages/common/.config/zsh/conf.d/20-example.zsh
```

Add this line:

```zsh
alias dotfiles-hello='echo "Hello from your dotfiles"'
```

Files in `conf.d/` load in name order. Do not use `40-secrets.zsh` or `50-secrets.zsh`: the
secret loader and its generated list use them.

## 2. Preview and link

```sh
make dry-run
make apply
```

In the dry run, look for a link to `.config/zsh/conf.d/20-example.zsh`.

Check the link:

```sh
readlink ~/.config/zsh/conf.d/20-example.zsh
```

The output must point to `packages/common/.config/zsh/conf.d/20-example.zsh`.

## 3. Test the alias

```sh
zsh -ic 'dotfiles-hello'
```

Expected output:

```text
Hello from your dotfiles
```

The alias works because the common `.zshrc` loads `~/.config/zsh/conf.d/*.zsh`.

## 4. Edit the file

```sh
$EDITOR ~/.config/zsh/conf.d/20-example.zsh
```

This home path is a link. You edit the repository file through it.

Confirm with:

```sh
git status --short
```

## Change an existing file

Edit the repository file directly, or edit its correct link in `$HOME`. For example:

```sh
$EDITOR packages/common/.tmux.conf
tmux source-file ~/.tmux.conf
```

Test the affected program. Do not edit generated targets; use the source listed in
[Generated files](../reference/generated-files.md).

## Remove the example

```sh
rm packages/common/.config/zsh/conf.d/20-example.zsh
make apply
```

Check the old target for a leftover link before you finish.

For a file that already exists only in `$HOME`, copy it into the package first. Then move the
original aside before running Stow.
