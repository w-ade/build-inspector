import SwiftUI
import AppKit

/// The v0 menu bar contents. Kept extremely small per spec:
///
/// Build Inspector
/// Inspector Mode        [ ON / OFF ]
/// Project Roots…
/// Show Confidence       [ checkbox ]
/// Mock Mode…
/// Debug Window…
/// About Build Inspector
/// Quit
struct MenuBarView: View {
    @ObservedObject var engine: InspectorEngine
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Group {
            Toggle("Inspector Mode", isOn: $engine.isInspectorModeOn)

            if !engine.permissionManager.isTrusted && !engine.isMockMode {
                Text("Accessibility permission required")
                    .foregroundStyle(.secondary)
            }

            Divider()

            Button("Project Roots…") { openWindow(id: "settings") }
            Toggle("Show Confidence", isOn: $engine.showConfidence)
            Toggle("Mock Mode", isOn: $engine.isMockMode)

            Divider()

            Button("Mock Mode Window…") { openWindow(id: "mock") }
            Button("Debug Window…") { openWindow(id: "debug") }

            Divider()

            Button("About Build Inspector") { openWindow(id: "about") }
            Button("Quit") { NSApplication.shared.terminate(nil) }
                .keyboardShortcut("q")
        }
    }
}
