# AGENTS.md

Instructions for AI coding agents working in this repository.

## Ground rules

- Do not claim functionality that does not exist. If a feature isn't built, say so — don't imply it works.
- The mock fixture (`lib/mockProject.ts`) is the current source of truth. This app does not scan real filesystems in v0.
- Every explanation must distinguish **Verified**, **Inferred**, and **Unverified** confidence. Never mark something Verified without direct supporting evidence (filename convention alone is not verification — package.json contents, framework docs, or explicit structure are).
- Prioritize project literacy over feature count. A smaller set of accurate, well-explained conventions beats a large set of shallow ones.
- Avoid fake AI functionality — no chat, no "ask AI" affordances, no simulated intelligence. This is a deterministic, data-driven tool.
- Keep dependencies light. Don't add a database, auth, analytics, an AI SDK, a component library, or a state-management framework without an explicit decision to do so.
- Preserve the minimal visual system: white/near-white background, graphite typography, light gray rules, dense but calm information. No gradients, no glassmorphism, no giant rounded cards.
- Do not add destructive filesystem behavior (moving, deleting, or renaming real files) without an explicit future decision. Build Inspector is read-only, by design, even when real scanning eventually arrives.

## Core principle

> Show what you know. Show what you verified. Never disguise inference as fact.
