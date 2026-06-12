# Penfold

Penfold is a local-first macOS Markdown editor built with SwiftUI and AppKit.

## Features

- Native macOS app shell with a fast, dependency-free startup path.
- Left sidebar for adding existing folders and browsing Markdown files.
- Raw, visual, preview, and split editor modes.
- Non-destructive visual editing: the visual mode styles Markdown syntax while keeping the source text intact.
- Rendered Markdown preview with headings, lists, task lists, blockquotes, tables, code fences, links, and inline emphasis.
- Configurable editor and preview fonts, font sizes, line height, launch mode, and theme.
- Keyboard shortcuts for common workspace and editor actions.
- Command palette with `Cmd+Shift+P`.
- Atomic saves, save-as, external modification warning, HTML export, and Finder reveal.
- Markdown document opening from Finder for packaged `.app` builds.

## Run

```bash
swift run Penfold
```

## Build a `.app`

```bash
./scripts/build-app.sh
open .build/Penfold.app
```

The generated app bundle is unsigned. Code signing, notarization, and auto-update wiring should be added before distribution.

## Keyboard Shortcuts

- `Cmd+O`: open file
- `Shift+Cmd+O`: add folder
- `Cmd+N`: new Markdown file
- `Cmd+S`: save
- `Shift+Cmd+S`: save as
- `Shift+Cmd+E`: export HTML
- `Cmd+1`: raw mode
- `Cmd+2`: visual mode
- `Cmd+3`: preview mode
- `Cmd+4`: split mode
- `Cmd+Plus` / `Cmd+Minus`: adjust font size
- `Cmd+Shift+P`: command palette
