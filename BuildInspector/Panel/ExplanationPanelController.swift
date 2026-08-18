import AppKit
import SwiftUI

/// Owns a single borderless, non-activating `NSPanel` used to show the
/// explanation card near the pointer.
///
/// Requirements honored here:
/// - never steals keyboard focus (`.nonactivatingPanel`, does not become key)
/// - floats above Finder (`.floating` level)
/// - does not interfere with dragging files (ignores mouse events)
@MainActor
final class ExplanationPanelController {
    private var panel: NSPanel?

    func show(node: ProjectNode, showConfidence: Bool) {
        let panel = panelInstance()
        let hosting = NSHostingView(rootView: ExplanationCardView(node: node, showConfidence: showConfidence))
        panel.contentView = hosting
        let size = hosting.fittingSize
        panel.setContentSize(size)
        positionNearPointer(panel: panel, size: size)
        panel.orderFrontRegardless()
    }

    func hide() {
        panel?.orderOut(nil)
    }

    private func panelInstance() -> NSPanel {
        if let panel { return panel }
        let newPanel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 260, height: 120),
            styleMask: [.nonactivatingPanel, .borderless],
            backing: .buffered,
            defer: false
        )
        newPanel.level = .floating
        newPanel.isOpaque = false
        newPanel.backgroundColor = .clear
        newPanel.hasShadow = false
        newPanel.ignoresMouseEvents = true
        newPanel.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        newPanel.hidesOnDeactivate = false
        newPanel.becomesKeyOnlyIfNeeded = true
        panel = newPanel
        return newPanel
    }

    private func positionNearPointer(panel: NSPanel, size: NSSize) {
        let mouseLocation = NSEvent.mouseLocation
        var origin = NSPoint(x: mouseLocation.x + 18, y: mouseLocation.y - size.height - 12)

        if let screen = NSScreen.screens.first(where: { $0.frame.contains(mouseLocation) }) ?? NSScreen.main {
            let frame = screen.visibleFrame
            if origin.x + size.width > frame.maxX {
                origin.x = mouseLocation.x - size.width - 18
            }
            if origin.y < frame.minY {
                origin.y = mouseLocation.y + 18
            }
        }
        panel.setFrameOrigin(origin)
    }
}
