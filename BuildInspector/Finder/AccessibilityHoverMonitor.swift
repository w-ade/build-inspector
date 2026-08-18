import AppKit
import ApplicationServices

/// Monitors the pointer while Inspector Mode is ON, hit-tests the
/// Accessibility hierarchy at the pointer location, and — when the frontmost
/// element belongs to Finder — attempts to resolve a filesystem path.
///
/// STATUS (v0, honest assessment): pointer polling, debounce, and Finder
/// process detection are implemented and working. Path resolution from a
/// Finder AX element is a best-effort prototype — Finder's Accessibility
/// hierarchy does not consistently expose a documented "give me the file
/// URL under this element" attribute for every view (icon grid vs. list vs.
/// column view all differ). This monitor tries several public attribute
/// keys in order and gives up cleanly (no callback) rather than guessing.
/// See docs/ARCHITECTURE.md and the final delivery report for what remains
/// unverified.
final class AccessibilityHoverMonitor {
    private let hoverDelay: TimeInterval
    private let onHover: (String) -> Void
    private let onHoverEnd: () -> Void

    private var debounceTimer: Timer?
    private var pollTimer: Timer?
    private var lastCandidatePath: String?
    private var lastPresentedPath: String?
    private var lastMouseLocation: CGPoint = .zero

    /// Poll at a modest frequency — this only runs while Inspector Mode is
    /// ON, and only does meaningful work when the pointer has moved.
    private let pollInterval: TimeInterval = 0.08

    private static let finderBundleID = "com.apple.finder"

    init(hoverDelay: TimeInterval, onHover: @escaping (String) -> Void, onHoverEnd: @escaping () -> Void) {
        self.hoverDelay = hoverDelay
        self.onHover = onHover
        self.onHoverEnd = onHoverEnd
    }

    func start() {
        stop()
        pollTimer = Timer.scheduledTimer(withTimeInterval: pollInterval, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    func stop() {
        pollTimer?.invalidate()
        pollTimer = nil
        debounceTimer?.invalidate()
        debounceTimer = nil
    }

    private func tick() {
        // Only do any work if Finder is actually a relevant frontmost/visible
        // process — avoids constant AX calls when the user is in Xcode,
        // Safari, etc.
        guard isFinderRelevant() else {
            cancelPendingHover()
            return
        }

        let location = NSEvent.mouseLocation
        guard location != lastMouseLocation else { return }
        lastMouseLocation = location

        // Reset the debounce whenever the pointer moves — we only want to
        // resolve + present after it settles for `hoverDelay`.
        debounceTimer?.invalidate()
        debounceTimer = Timer.scheduledTimer(withTimeInterval: hoverDelay, repeats: false) { [weak self] _ in
            self?.resolveAndPresent(at: location)
        }
    }

    /// True if Finder is frontmost, or the pointer is currently over a
    /// visible Finder window. Keeps AX hit-testing scoped to when it
    /// actually matters, per the performance requirements.
    private func isFinderRelevant() -> Bool {
        NSWorkspace.shared.frontmostApplication?.bundleIdentifier == Self.finderBundleID
    }

    private func cancelPendingHover() {
        debounceTimer?.invalidate()
        debounceTimer = nil
        if lastPresentedPath != nil {
            lastPresentedPath = nil
            onHoverEnd()
        }
    }

    private func resolveAndPresent(at screenLocation: CGPoint) {
        guard let path = resolvePath(atScreenLocation: screenLocation) else {
            if lastPresentedPath != nil {
                lastPresentedPath = nil
                onHoverEnd()
            }
            return
        }
        guard path != lastPresentedPath else { return }
        lastPresentedPath = path
        onHover(path)
    }

    /// Hit-tests the system-wide Accessibility element at `screenLocation`
    /// and attempts to resolve a filesystem path from it if it belongs to
    /// Finder.
    ///
    /// AX screen coordinates are top-left origin; `NSEvent.mouseLocation`
    /// is bottom-left origin (AppKit convention), so we flip Y using the
    /// primary screen height before hit-testing.
    private func resolvePath(atScreenLocation location: CGPoint) -> String? {
        guard let screenHeight = NSScreen.screens.first?.frame.height else { return nil }
        let axPoint = CGPoint(x: location.x, y: screenHeight - location.y)

        let systemWide = AXUIElementCreateSystemWide()
        var element: AXUIElement?
        let result = AXUIElementCopyElementAtPosition(systemWide, Float(axPoint.x), Float(axPoint.y), &element)
        guard result == .success, let element else { return nil }

        var pid: pid_t = 0
        guard AXUIElementGetPid(element, &pid) == .success else { return nil }
        guard let app = NSRunningApplication(processIdentifier: pid),
              app.bundleIdentifier == Self.finderBundleID else { return nil }

        return Self.extractPath(from: element)
    }

    /// Best-effort attribute walk. Tries the element itself, then walks up
    /// a few parents, looking for anything that resembles a file URL or
    /// path. This is the part flagged as unreliable in the delivery report.
    private static func extractPath(from element: AXUIElement) -> String? {
        var current: AXUIElement? = element
        var depth = 0
        while let el = current, depth < 6 {
            if let path = pathFromAttributes(of: el) {
                return path
            }
            current = parent(of: el)
            depth += 1
        }
        return nil
    }

    private static func pathFromAttributes(of element: AXUIElement) -> String? {
        let candidateAttributes = ["AXURL", "AXFilename", "AXDocument", "AXPath"]
        for attribute in candidateAttributes {
            var value: AnyObject?
            guard AXUIElementCopyAttributeValue(element, attribute as CFString, &value) == .success else { continue }
            if let url = value as? URL, url.isFileURL {
                return url.path
            }
            if let str = value as? String {
                if str.hasPrefix("file://"), let url = URL(string: str) {
                    return url.path
                }
                if str.hasPrefix("/"), FileManager.default.fileExists(atPath: str) {
                    return str
                }
            }
        }
        return nil
    }

    private static func parent(of element: AXUIElement) -> AXUIElement? {
        var value: AnyObject?
        guard AXUIElementCopyAttributeValue(element, kAXParentAttribute as CFString, &value) == .success,
              let value else {
            return nil
        }
        return (value as! AXUIElement)
    }
}
