# Add an MCP server

You will add Sequential Thinking for the personal profile and check the generated MCP file.

Node.js and `npx` come from the mise setup.

## 1. Edit the personal layer

Open `templates/pi/mcp.profile-personal.json`. Keep Camoufox and add the second server:

```json
{
  "mcpServers": {
    "camoufox": {
      "command": "uvx",
      "args": ["camoufox-playwright-mcp"]
    },
    "sequential-thinking": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-sequential-thinking"]
    }
  }
}
```

Use `mcp.base.json` for every machine. Use `mcp.profile-work.json` for work. Optional OS layers use
`mcp.os-linux.json` and `mcp.os-macos.json`.

Do not put access tokens in this file.

## 2. Validate and preview

```sh
jq empty templates/pi/mcp.profile-personal.json
make dry-run ARGS="--profile personal"
```

Review the diff for `~/.pi/agent/mcp.json`.

## 3. Apply and check

```sh
make apply ARGS="--profile personal"
jq -r '.mcpServers["sequential-thinking"].command' ~/.pi/agent/mcp.json
```

Expected output:

```text
npx
```

Removing a server from a template does not remove it from an existing local JSON file. Remove that
local entry separately after making a backup.
