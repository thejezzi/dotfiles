# Change pi settings

You will change a shared setting, preview the JSON diff, and check the generated file.

The example changes the pi theme to `light`.

## 1. Edit the base layer

Open `templates/pi/settings.base.json`:

```sh
$EDITOR templates/pi/settings.base.json
```

Change:

```json
"theme": "light"
```

Use a base layer for every machine. Use an OS or profile layer for a smaller scope. See
[Generated files](../reference/generated-files.md#json-layers).

## 2. Validate and preview

```sh
jq empty templates/pi/settings.base.json
make dry-run
```

Look for the diff of `~/.pi/agent/settings.json`.

## 3. Apply and check

```sh
make apply
jq -r '.theme' ~/.pi/agent/settings.json
```

Expected output:

```text
light
```

Do not edit the generated file to share a change. The next render uses the templates again.

Local keys that are not in a template survive. A template replaces a local scalar with the same key.
Array values are combined. See the full [merge rules](../reference/generated-files.md#merge-rules).
