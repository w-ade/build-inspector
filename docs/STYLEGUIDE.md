# Style Guide

## Visual direction

Think: macOS inspector + Finder + Spotlight + developer utility.

Not: SaaS dashboard, AI assistant bubble, chatbot, giant card UI.

- System typography (SF Pro via `.system` fonts). No custom type families for v0.
- The floating explanation card uses `.regularMaterial`, a hairline border, and a soft shadow — the same visual language as a native inspector popover, not a marketing card.
- Confidence is shown as a small colored dot + label (green/orange/gray for Verified/Inferred/Unverified), not a badge or pill that competes for attention.
- Card width is fixed and small (260pt). No huge popovers, no scrolling walls of text — if an explanation needs more than a few sentences, it's too long for this surface.

## Interaction

- Inspector Mode ON/OFF must be reachable in one click from the menu bar.
- The floating panel must never steal keyboard focus (`.nonactivatingPanel`) and must never intercept mouse events that would interfere with dragging files in Finder (`ignoresMouseEvents = true`).
- Appear only after a deliberate hover delay (~450ms default); disappear immediately when the pointer leaves.

## Copy

- Information-first. State the role, then the description, then supporting facts (route, project, framework, git, related paths), then confidence.
- Never use hedge words to imply confidence that hasn't been earned ("probably", "likely this is...") — either the fact is `Verified`/`Inferred` with an honest description, or it's `Unverified` and says so plainly.
- No exclamation points, no "Oops!", no personality. This is a utility, not an assistant.

## Code style

- Prefer small, single-responsibility files under the module layout in `docs/ARCHITECTURE.md` over large multi-purpose files.
- Every public type in `Analysis/` and `Model/` should have a doc comment explaining *why* it exists, not just what it does — this codebase's whole premise is explaining intent, so its own code should model that.
- No force-unwraps in analysis code that touches the filesystem or Accessibility APIs — always fail to `nil`/`.unverified` rather than crash.
