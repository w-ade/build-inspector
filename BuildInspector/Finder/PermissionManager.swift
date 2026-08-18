import AppKit
import Combine
import ApplicationServices

/// Wraps macOS Accessibility permission (`AXIsProcessTrusted`).
///
/// Never fails silently: the UI always shows current status and a path to
/// fix it, and Inspector Mode refuses to turn on without it.
@MainActor
final class PermissionManager: ObservableObject {
    @Published private(set) var isTrusted: Bool = AXIsProcessTrusted()

    func refreshStatus() {
        isTrusted = AXIsProcessTrusted()
    }

    /// Prompts the system Accessibility permission dialog if not yet trusted.
    func requestPermission() {
        let options: NSDictionary = [kAXTrustedCheckOptionPrompt.takeRetainedValue() as String: true]
        isTrusted = AXIsProcessTrustedWithOptions(options)
    }

    /// Opens System Settings → Privacy & Security → Accessibility.
    func openSystemSettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") else { return }
        NSWorkspace.shared.open(url)
    }
}
