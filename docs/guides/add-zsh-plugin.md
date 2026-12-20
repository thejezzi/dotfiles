# Add a Zsh plugin

You will clone a custom Oh My Zsh plugin and enable it in `.zshrc`.

This example uses `zsh-autopair`.

## 1. Add the clone source

```sh
printf 'zsh-autopair\thttps://github.com/hlissner/zsh-autopair.git\n' \
  >> manifest/zsh-plugins.tsv
```

Use a literal tab between the plugin name and URL. The `printf` command adds it for you.

## 2. Enable the plugin

Open `packages/common/.zshrc`. Add `zsh-autopair` to the existing `plugins=(...)` list.

Do not replace the existing names.

A built-in Oh My Zsh plugin only needs this step. It does not need a manifest row.

## 3. Install and test

```sh
make dry-run
make apply
zsh -ic exit
```

Check the clone:

```sh
test -d ~/.oh-my-zsh/custom/plugins/zsh-autopair && echo installed
```

Expected output:

```text
installed
```

If the plugin needs another command, add that command with [Add a tool](add-tool.md).

Some plugins need direct sourcing instead of the `plugins` list. Follow the plugin documentation and
keep `manifest/zsh-plugins.tsv` in sync.
