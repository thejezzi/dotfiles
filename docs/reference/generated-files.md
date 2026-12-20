# Generated files and JSON merging

Generated files belong to the local machine. Edit their repository source, not the generated target.

## Files

| Target | Source | Behavior |
| --- | --- | --- |
| `~/.config/dotfiles/profile` | `--profile` | Saved during a normal profile change. |
| `~/.config/zsh/conf.d/50-secrets.zsh` | `manifest/secrets.tsv` and `~/.config/dotfiles/secrets.tsv` | One loader line per existing GPG file. |
| `~/.pi/agent/settings.json` | `templates/pi/settings.*.json` | Written when merged content changes. |
| `~/.pi/agent/mcp.json` | `templates/pi/mcp.*.json` | Written when merged content changes. |

The loader function lives in `40-secrets.zsh` (linked from `packages/common/`). The first version
of the generated file was called `50-work.zsh`. The setup removes it if it has the generated marker.

The setup does not manage `~/.gitconfig`. pi reads skills from `~/.agents/skills/` itself.

## JSON layers

Settings and MCP files use the same layer order:

1. Existing target
2. `*.base.json`
3. `*.os-linux.json` or `*.os-macos.json`
4. `*.profile-personal.json` or `*.profile-work.json`

Missing layers are skipped. The current tree contains base and profile layers; OS layers are
optional.

## Merge rules

- Objects merge recursively.
- Arrays form a union without duplicate values.
- Later scalar values replace earlier values.
- Later value types replace earlier types when one side is not the same object or array type.
- Unknown local object keys survive.
- Repository layers replace local scalar values with the same key.
- There is no deletion marker.

Removing an array item or key from a template does not remove it from an existing target. Clean the
local JSON file separately on each machine.

The renderer writes through symbolic links. It needs `jq`. Without `jq`, it warns and skips the
target without failing the render step. Dry-run JSON diffs are limited to 40 lines per target.

## Current layers

| File | Adds or selects |
| --- | --- |
| `settings.base.json` | Theme, thinking display, telemetry, and shared pi packages |
| `settings.profile-personal.json` | Personal provider, model, thinking level, and model list |
| `settings.profile-work.json` | Work provider, model, thinking level, and extra packages |
| `mcp.base.json` | Draw.io and Playwright |
| `mcp.profile-personal.json` | Camoufox |
| `mcp.profile-work.json` | Bitbucket, Excalidraw, and REA |

The setup does not check whether every referenced provider, model, or MCP package is available.
