# Build Inspector

> Explain project files and folders directly where they live on your Mac.

Build Inspector is a native macOS menu bar utility. Turn Inspector Mode on, hover a file or folder inside a recognized software project in Finder, and after a short delay a small floating card explains what it is, what it does, why it exists, and how confident that explanation is.

It is **not** a file manager and **not** a Finder replacement. It is a project-literacy layer.

## Relationship to Build Explorer

Build Explorer is the full project/file-tree inspection interface. Build Inspector is its tiny ambient companion — same explanation system, brought into Finder itself via the menu bar.

The two share a conceptual data model (`ProjectNode`, see `docs/ARCHITECTURE.md`) so the analysis logic can eventually move into a shared "project understanding core" used by Build Explorer, Build Inspector, and SLUJ. That shared package does not exist yet — v0 keeps the model *compatible* with that direction without building it.

## Current scope (v0)

- Menu bar item with an explicit ON/OFF Inspector Mode toggle (defaults OFF)
- Configurable project roots (seeded with `~/Projects`)
- Mock Mode: simulate hovering known paths in a chosen project, without needing real Finder hover to work, to validate the explanation model and UI
- A small, hand-verified explanation vocabulary for common Node/React/Next.js project files and folders
- Next.js App Router awareness (`page.tsx` → route, `route.ts` → API route, `[slug]` dynamic segments, `(group)` route groups, `@slot` parallel routes)
- Read-only Git status per path
- Every explanation carries a confidence state: **Verified**, **Inferred**, or **Unverified** — never invented certainty
- A prototype real-Finder hover path via the macOS Accessibility API (see "Known limitations" below)
- A Debug window showing the raw hover path, detected project/framework, classification, and evidence trail
- A read-only test suite (`BuildInspectorTests`) exercising the classification logic against a synthetic fixture project

## Accessibility permission

To resolve *which* file or folder is under the pointer in Finder, Build Inspector uses the macOS Accessibility API (`AXUIElementCopyElementAtPosition`) to hit-test the system-wide UI hierarchy. This requires the user to grant Accessibility permission in **System Settings → Privacy & Security → Accessibility**.

Build Inspector never reads keystrokes, never simulates input, and never modifies anything — it only reads UI element attributes to resolve a path. The Settings window's Permissions tab shows current status and can open System Settings directly.

## Known limitations (honest status)

Real Finder hover resolution is a **prototype**, not a finished feature. Pointer polling, hover debounce, and detecting "is Finder frontmost" all work. Resolving a concrete filesystem path from the Accessibility element under the pointer is best-effort: Finder's AX hierarchy does not expose a single documented "give me the file URL here" attribute consistently across icon view, list view, and column view. `AccessibilityHoverMonitor` tries several public attribute keys and gives up cleanly (no card shown) rather than guessing a wrong path. See `docs/ARCHITECTURE.md` for what was tried and what remains open.

Because of this, **Mock Mode is the reliable way to exercise the full explanation pipeline today** — it drives the same `RoleClassifier` and floating panel with a chosen path instead of a live Finder hover.

## Building and running

Requires Xcode 15+/macOS 14+, and [XcodeGen](https://github.com/yonaskolb/XcodeGen) to (re)generate the `.xcodeproj` from `project.yml`:

```sh
brew install xcodegen   # if not already installed
xcodegen generate
open BuildInspector.xcodeproj
```

Or from the command line:

```sh
xcodegen generate
xcodebuild -project BuildInspector.xcodeproj -scheme BuildInspector -configuration Debug build
xcodebuild -project BuildInspector.xcodeproj -scheme BuildInspector -configuration Debug test
```

The app has no Dock icon or main window (`LSUIElement`) — after launch, look for the magnifying-glass icon in the menu bar.

## Safety

Build Inspector is read-only. It never moves, deletes, renames, or edits files; never runs project scripts or builds; never mutates Git state. See `AGENTS.md` and `DECISIONS.md`.
