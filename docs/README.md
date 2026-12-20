# Documentation

Use a **guide** to complete a task. Use the **reference** to look up exact behavior.

## Guides

### Start here

- [Install the dotfiles](guides/install.md) — set up one machine and check the result.
- [Edit a dotfile](guides/edit-dotfiles.md) — add a Zsh fragment and see it work.
- [Fix a Stow conflict](guides/fix-stow-conflict.md) — keep your data when a file blocks a link.

### Add software and plugins

- [Add a tool](guides/add-tool.md) — use a system package, mise, or Homebrew.
- [Add a Zsh plugin](guides/add-zsh-plugin.md)
- [Add a tmux plugin](guides/add-tmux-plugin.md)
- [Add a font](guides/add-font.md)

### Configure agents

- [Change pi settings](guides/change-pi-settings.md)
- [Add an MCP server](guides/add-mcp-server.md)
- [Add an agent skill](guides/add-agent-skill.md)

### Secrets and work settings

- [Add a secret](guides/add-secret.md)
- [Set up a work machine](guides/use-work-profile.md)

### Develop the repository

- [Extend the installer](guides/extend-installer.md)
- [Test and publish a change](guides/test-and-publish.md)

## Reference

- [Commands and environment variables](reference/commands.md)
- [Repository layout and modules](reference/layout.md)
- [Stow packages and conflict rules](reference/stow.md)
- [Manifest formats](reference/manifests.md)
- [Generated files and JSON merging](reference/generated-files.md)
- [Tool sources and limits](reference/tools.md)
- [Tests and checks](reference/testing.md)

## Writing rules

The structure follows [Diátaxis](https://diataxis.fr/). Each guide solves one problem. Each fact has
one home. Pages use short sentences and small examples. Other pages link instead of repeating the
same details.
