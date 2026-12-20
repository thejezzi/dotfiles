# Add a tmux plugin

You will declare a GitHub plugin, clone it, and load it in tmux.

This example uses `tmux-plugins/tmux-logging`.

## 1. Declare the plugin

Edit `packages/common/.tmux.conf`:

```sh
$EDITOR packages/common/.tmux.conf
```

Add this line with the other plugin declarations:

```tmux
set -g @plugin 'tmux-plugins/tmux-logging'
```

Keep this TPM startup line at the bottom:

```tmux
run '~/.tmux/plugins/tpm/tpm'
```

The installer supports `owner/repository` and builds a GitHub URL. Commented lines are ignored.

## 2. Install and reload

```sh
make dry-run
make apply
tmux source-file ~/.tmux.conf
```

Check the clone:

```sh
test -d ~/.tmux/plugins/tmux-logging && echo installed
```

Expected output:

```text
installed
```

Test the plugin's keys inside tmux. Add any required command with [Add a tool](add-tool.md).
