# Changelog

## 0.1.0 — v0 scaffold (2026-08-17)

- Scaffolded native macOS menu bar app (SwiftUI `MenuBarExtra`, XcodeGen-generated `.xcodeproj`)
- Added Inspector Mode (explicit ON/OFF, defaults OFF)
- Added the shared `ProjectNode` / `Confidence` / `GitState` / `FrameworkKind` data model
- Added project detector (walks upward for `.git`, `package.json`, `Package.swift`, `.xcodeproj`/`.xcworkspace`, `Cargo.toml`, `pyproject.toml`)
- Added framework detector (reads `package.json` dependencies for Next.js/React/Node)
- Added the v0 explanation vocabulary (`src/`, `src/app/`, `package.json`, `README.md`, etc.)
- Added Next.js App Router awareness (page routes, API routes, dynamic segments, route groups, parallel routes)
- Added conservative related-path detection (e.g. page directory ↔ matching `api/` directory)
- Added read-only Git status reader (`git status --porcelain`)
- Added the floating explanation panel (non-activating `NSPanel`, positioned near the pointer)
- Added Mock Mode for exercising the explanation pipeline without live Finder hover
- Began the Finder Accessibility hover prototype (pointer polling, debounce, Finder-frontmost gating, best-effort AX path resolution) — status: prototype, not yet reliable across all Finder view modes
- Added Settings window (General, Project Roots, Permissions tabs)
- Added Debug window (raw hover path, detected project/framework, classification, evidence trail)
- Added `RoleClassifierTests` covering route resolution, framework detection, and the unverified fallback
