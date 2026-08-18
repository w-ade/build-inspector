# AGENTS.md

Instructions for AI coding agents working in this repository.

## Read-only constraint

Build Inspector, the product, is read-only: it never moves, deletes, renames, or edits project files; never runs builds or scripts; never mutates Git state. Code changes that give the app any write/mutate capability over inspected projects are out of scope unless a human explicitly redesigns this constraint.

## Never infer confidence dishonestly

Every `ProjectNode` carries a `Confidence` (`Verified` / `Inferred` / `Unverified`). Do not mark something `Verified` unless it is directly determined from filesystem structure, file contents, strong framework convention, package/config files, route structure, Git state, or known project documentation. When in doubt, `Unverified` is the correct answer — prefer admitting uncertainty over confidently explaining something incorrectly.

## Preserve native macOS architecture

- Swift + SwiftUI, AppKit only where SwiftUI can't do the job (floating `NSPanel`, Accessibility APIs).
- No Electron. No web wrapper. No bundling a browser engine.
- Public APIs only — no private API hacks for Accessibility/Finder integration, even if it would make hover resolution more reliable.

## Performance matters

- Inspector Mode must do nothing when OFF.
- When ON, only poll/analyze while Finder is frontmost/relevant.
- Cache analysis results (see `Cache/AnalysisCache.swift`) instead of re-walking the filesystem on every pointer move.
- Do not add continuous or high-frequency Git operations.

## Keep the app tiny

Resist scope creep. The "Future ideas" section of the original spec (AI explanations, click-through to Build Explorer, SLUJ integration, other language/framework support, Spotlight integration, Finder contextual menus, etc.) is intentionally **documentation-only** for now — do not implement it without explicit direction.

## Shared data model direction

`ProjectNode` (see `docs/ARCHITECTURE.md`) is written to eventually be reusable by Build Explorer and SLUJ. Keep it framework-agnostic and UI-agnostic. Don't couple the macOS UI layer directly to filesystem or Accessibility APIs — go through `RoleClassifier` / `InspectorEngine`.

## Rebuilding after source changes

This project uses XcodeGen (`project.yml` → `BuildInspector.xcodeproj`). If you add/remove/move Swift files, run `xcodegen generate` again before building — the `.xcodeproj` is generated, not hand-maintained.
