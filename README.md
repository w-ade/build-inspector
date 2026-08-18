# Build Inspector

> Understand how a project is put together.

Build Inspector is an experimental project-literacy interface for exploring software repositories. Instead of only showing filenames, it explains what project structures mean and why they exist.

## What it does

- Visualizes a project tree
- Explains files and directories in plain language
- Recognizes framework conventions (starting with Next.js)
- Explains routes — pages, API routes, dynamic segments, route groups, parallel routes
- Shows relationships between related files
- Distinguishes **Verified**, **Inferred**, and **Unverified** knowledge, and never disguises a guess as a fact

## Current status

v0 currently uses a deterministic mock Next.js project. Real filesystem scanning comes later. Nothing in this app reads from or writes to a real repository yet.

## Why

Modern software projects are full of conventions — `page.tsx`, `[slug]`, `(group)`, `@slot`, `route.ts` — that are obvious once you know them and confusing before you do. Build Inspector makes those conventions visible, and is explicit about the difference between what it has verified and what it is guessing.

## Run locally

```
npm install
npm run dev
```

Then open [http://localhost:3000](http://localhost:3000).

## Roadmap

Documented for direction, not yet implemented:

- Real local repository scanning
- Framework detection beyond Next.js
- Live Git status
- Dependency-graph relationships
- Build Explorer–style current/proposed views
- Additional framework support
- Possible SLUJ integration

## Project structure

- `lib/mockProject.ts` — the mock project fixture and its data model (the current source of truth)
- `lib/types.ts` — the `ProjectNode` data model
- `lib/search.ts` — search/filter logic over the tree
- `components/` — Tree, Inspector, RoutesView, TopBar, StatusBar
- `app/page.tsx` — the product itself, at `/`

See `AGENTS.md` for ground rules and `DECISIONS.md` for why the project is built this way.
