# Changelog

## v0.1.0 — Standalone web prototype

- Standalone Next.js (App Router, TypeScript) web scaffold, replacing the earlier native macOS menu bar experiment (preserved under `legacy-macos-menubar-prototype/`)
- Deterministic mock Next.js project fixture (`lib/mockProject.ts`) modeling a realistic app: docs, public assets, scripts, experiments, archive, and a full `src/` tree
- Interactive project tree with expand/collapse and keyboard-accessible selection
- Inspector panel showing name, path, semantic role, route, description, why it exists, related items, evidence, Git state, and confidence
- Semantic role vocabulary for common project directories and files
- Accurate Next.js App Router route explanations: pages, API routes (`route.ts`), dynamic segments (`[slug]`), route groups (`(marketing)`), and parallel routes (`@modal`)
- Verified / Inferred / Unverified confidence model, including a deliberately unresolved fixture (`src/lib/mystery.ts`)
- Search across file name, path, and role
- Optional Routes view: a flat list of every browser/API route derived from the mock data
