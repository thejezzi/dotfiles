---
name: design-frontend
description: Visual-first UI design and iteration loop using headless browser screenshots for visual critique instead of blind code edits or relying only on tests. Use when designing UI components, polishing frontend layouts, styling pages, checking visual bugs, or when the user asks to visually evaluate or screenshot the frontend.
---

# Design Frontend

Visual-first design loop: build UI, capture the real render, critique the image, and iterate. Tests verify business logic; screenshots verify visual hierarchy, rhythm, contrast, and alignment.

## The Visual Design Loop

```
1. Implement / Tweak CSS & Components
   ↓
2. Capture Screenshot (scripts/screenshot.js)
   ↓
3. Read Image via `read` / `hypa_read`
   ↓
4. Visual Critique & Layout Fixes
   ↓
5. Repeat until visually polished
```

## Quick Start

Run the bundled headless capture script (with built-in CDP timeout guards):

```bash
node /home/flo/.pi/agent/skills/design-frontend/scripts/screenshot.js <url> [outPath] [--width=440] [--height=1100] [--cookie="name=val"] [--timeout=5000]
```

Then inspect the rendered PNG directly:

```
read(path: "/tmp/ui_preview.png")
```

## Visual Critique Checklist

When evaluating the rendered image, scan for:

- **Typography & Alignment:** Tabular numbers for currencies/data (`font-variant-numeric: tabular-nums`), consistent baseline alignment, proper line heights.
- **Spacing & Rhythm:** Balanced padding/margins, no accidental cramped or floating elements, clear visual grouping.
- **Responsive Constraints:** Long text truncation (`text-overflow: ellipsis` vs. multi-line wrap), form inputs not clipped on narrow screens (<440px).
- **Interactive Elements:** Crisp SVG icons (no fuzzy Unicode glyphs), aligned icon buttons, clear active/hover/focus states.
- **Visual Noise & Collisions:** Double disclosure markers on `<details>`, border clashes, missing contrast between paper/cards and background.
- **Theme Authenticity:** Adherence to the design concept (e.g. thermal receipt textures, jagged rip edges, coupon dashes).

## Workflows

### 1. Identify Port & Dev Server
Check which port the app is listening on before capturing (`ss -tulpn` or dev server output).

### 2. Authenticated Screens
If the view requires session cookies, obtain the cookie via server action POST and pass `--cookie="kassenzettel_session=..."` to the screenshot script.

### 3. Mobile vs. Desktop Viewports
- Mobile / narrow viewport: `--width=440 --height=1100` (default)
- Tablet / Desktop: `--width=1024 --height=900`

### 4. Fast Iteration
Always set a strict timeout (<= 5s) on screenshot commands to prevent hanging processes.
