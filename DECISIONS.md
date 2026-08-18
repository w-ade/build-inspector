# Decisions

1. **Build Inspector is a project-literacy utility, not a file manager.** It never replaces or duplicates Finder's job of moving/organizing files — it only explains what's already there.
2. **Inspector Mode is explicit ON/OFF and defaults OFF.** No ambient monitoring happens until the user turns it on; nothing runs at first launch beyond the menu bar item itself.
3. **Explanations use Verified / Inferred / Unverified states.** Confidence is a first-class field on every explanation, not an afterthought. The system prefers admitting uncertainty over confidently explaining something incorrectly.
4. **The app uses native macOS APIs.** Swift, SwiftUI, AppKit where necessary, `MenuBarExtra`, public Accessibility APIs. No Electron, no web wrapper.
5. **v0 is read-only.** No writes, moves, deletes, renames, script execution, build triggering, or Git mutation, ever.
6. **Analysis is lazy and scoped to configured project roots.** Build Inspector never inspects the whole filesystem by default; it only activates inside directories the user has explicitly added as project roots.

## Additional implementation decisions

7. **XcodeGen over a hand-maintained `.xcodeproj`.** `project.yml` is the source of truth; the `.xcodeproj` is regenerated, which keeps project structure reviewable as text and avoids Xcode-project merge conflicts.
8. **App Sandbox is off.** The Accessibility hit-testing APIs this app depends on (`AXUIElementCopyElementAtPosition` against another process) do not function under App Sandbox. This is a deliberate tradeoff for a developer-utility-class app distributed outside the Mac App Store; it is not a step toward broader system access.
9. **Mock Mode ships as a first-class menu item, not a debug-only hack.** Because real Finder hover resolution is genuinely hard to get fully reliable (see README "Known limitations"), Mock Mode is how the explanation model and UI get validated independently of that risk.
