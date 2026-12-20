# Add an agent skill

You will create a small shared skill and link it into pi.

## 1. Create the skill

```sh
mkdir -p packages/agents/.agents/skills/hello-dotfiles
$EDITOR packages/agents/.agents/skills/hello-dotfiles/SKILL.md
```

Add this minimal skill:

```markdown
---
name: hello-dotfiles
description: Say hello when the user runs /hello-dotfiles.
---

# Hello dotfiles

Reply with `Hello from your dotfiles`.
```

Use a direct child directory of `.agents/skills/`. Put supporting scripts and files beside
`SKILL.md`.

Make a directly executed script executable:

```sh
chmod +x path/to/script.sh
```

## 2. Link the skill

```sh
make dry-run
make apply
```

The setup links the directory into `~/.agents/skills/`. pi reads that directory itself.

## 3. Check the result

```sh
test -f ~/.agents/skills/hello-dotfiles/SKILL.md && echo linked
```

Expected output:

```text
linked
```

Follow the existing `write-a-skill` skill for larger skills and their structure.
