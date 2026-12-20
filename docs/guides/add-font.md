# Add a font

You will add JetBrainsMono Nerd Font to the font manifest and install it.

## 1. Add the manifest row

```sh
printf 'JetBrainsMono\tJetBrainsMono Nerd Font\tJetBrainsMonoNerdFont-Regular.ttf\n' \
  >> manifest/fonts.tsv
```

The columns are:

1. Release archive name without `.tar.xz`
2. Font family used by Linux detection
3. Font file used by macOS detection

Check these values against the Nerd Fonts release when you add another font. Wrong detection values
cause repeated downloads.

## 2. Install

```sh
make dry-run
make apply
```

On Linux, check the family:

```sh
fc-list : family | grep -i 'JetBrainsMono Nerd Font'
```

On macOS, check the file:

```sh
test -f ~/Library/Fonts/JetBrainsMonoNerdFont-Regular.ttf && echo installed
```

Select the font in your terminal after the check succeeds.

See [Manifest formats](../reference/manifests.md#fonts) for the format.
