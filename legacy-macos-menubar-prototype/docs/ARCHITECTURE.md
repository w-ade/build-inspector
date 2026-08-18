# Architecture

## Pipeline

```text
Finder
   ↓
Accessibility hit test        (AccessibilityHoverMonitor)
   ↓
filesystem path
   ↓
project detector              (ProjectDetector — walk up for .git/package.json/etc.)
   ↓
framework detector            (FrameworkDetector — parse package.json)
   ↓
role classifier               (RoleClassifier — routes → vocabulary → unverified fallback)
   ↓
explanation                   (ProjectNode)
   ↓
floating panel                (ExplanationPanelController + ExplanationCardView)
```

Mock Mode short-circuits the first step: `InspectorEngine.simulateHover(path:)` calls straight into the same `RoleClassifier` used by the real pipeline, so the explanation logic and UI are exercised identically either way.

## Module layout

```text
BuildInspector/
├── App/
│   ├── BuildInspectorApp.swift     — @main, Scene graph (MenuBarExtra + 4 utility windows)
│   ├── InspectorEngine.swift       — state machine: Inspector Mode on/off, dispatch, caching
│   ├── MenuBarView.swift           — v0 menu contents
│   └── AboutView.swift
├── Model/
│   ├── ProjectNode.swift           — shared analysis result (see below)
│   └── ProjectRoot.swift           — configured project roots + persistence
├── Analysis/
│   ├── ProjectDetector.swift       — nearest project marker, walking up to a root boundary
│   ├── FrameworkDetector.swift     — package.json → FrameworkKind
│   ├── RouteAnalyzer.swift         — Next.js App Router convention → route string
│   ├── ExplanationLibrary.swift    — hand-verified vocabulary table
│   ├── RoleClassifier.swift        — combines the above into a ProjectNode
│   └── GitStateReader.swift        — read-only `git status --porcelain`
├── Cache/
│   └── AnalysisCache.swift         — path → ProjectNode, TTL-based
├── Finder/
│   ├── AccessibilityHoverMonitor.swift — pointer polling + AX hit test (prototype)
│   └── PermissionManager.swift     — AXIsProcessTrusted wrapper
├── Panel/
│   ├── ExplanationPanelController.swift — non-activating floating NSPanel
│   └── ExplanationCardView.swift   — the card's SwiftUI content
├── Mock/
│   └── MockModeView.swift          — simulate hovering a chosen path
├── Settings/
│   ├── SettingsView.swift          — General / Project Roots / Permissions
│   └── LaunchAtLogin.swift         — SMAppService wrapper
└── Debug/
    └── DebugWindowView.swift       — raw hover path, classification, evidence trail
```

## The `ProjectNode` model

```text
ProjectNode
  path              absolute filesystem path
  name              display name
  kind              file | directory
  role              short label, e.g. "App Router"
  description       1–3 sentence plain-language explanation
  frameworkMeaning  optional framework-specific context
  route             optional resolved Next.js route
  relatedPaths      conservatively-derived related paths + why
  gitState          Clean | Modified | Untracked | Ignored | ...
  confidence        Verified | Inferred | Unverified
  evidence          short trail of *why* this confidence was assigned
  projectName       owning project's directory name
  framework         detected FrameworkKind
```

This shape is intentionally the same one described in the original product brief as the target for a future shared "project understanding core" consumed by Build Explorer, Build Inspector, and SLUJ. No shared package exists yet — this repository just avoids designing itself into a corner that would make extracting one later hard. Concretely: the macOS UI layer never reads the filesystem or calls Accessibility APIs directly — everything flows through `RoleClassifier.classify(path:projectRoots:) -> ProjectNode?`, so that function (and its dependencies) could move into a separate package with no UI-layer changes beyond the import.

## Finder Accessibility hover: what was tried, what remains open

**Working:**
- Global pointer polling via `NSEvent.mouseLocation` on a lightweight timer, only while Inspector Mode is ON.
- Gating all AX work behind "is Finder the frontmost application" so the monitor is inert when the user is in any other app.
- Hover debounce (~450ms configurable) so a card doesn't flash while the pointer is merely passing through.
- System-wide hit test via `AXUIElementCreateSystemWide()` + `AXUIElementCopyElementAtPosition`, and confirming the resulting element's owning process is `com.apple.finder` via its pid.

**Prototype / unverified:**
- Extracting a concrete filesystem path from the hit-tested AX element. Finder's Accessibility tree differs across icon view, list view, column view, and Gallery view, and does not expose one documented "file URL here" attribute consistently. `AccessibilityHoverMonitor.extractPath(from:)` walks up to 6 parent elements trying `AXURL`, `AXFilename`, `AXDocument`, and `AXPath` attributes, and returns `nil` (no card shown) if none resolve — deliberately choosing "say nothing" over "show a wrong path."
- This was not validated against a live, interactive hover session in every Finder view mode as part of this v0 delivery (see the delivery report / CHANGELOG for exact status at time of writing). Real-world validation and, if needed, a different resolution strategy (e.g. reading Finder's current selection via `AXSelectedChildren` when the window is key, as a fallback to pure pointer hit-testing) is the next concrete step.

## Caching and performance

`AnalysisCache` is a simple `path → ProjectNode` map with a 30-second TTL, guarded by a lock. It exists so repeated hovers over the same items (very common — a user's pointer often revisits the same folder) don't re-run `ProjectDetector`/`FrameworkDetector`/`GitStateReader` every time. A future version should invalidate based on filesystem modification time instead of a flat TTL; that is intentionally deferred (see DECISIONS.md's spirit of "don't build the shared package now").
