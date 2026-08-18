import SwiftUI

/// Build Inspector — a menu bar utility that explains project files and
/// folders directly where they live in Finder. See README.md and
/// docs/ARCHITECTURE.md.
///
/// The app has no Dock icon or main window by design (see Info.plist,
/// LSUIElement = true). The entire persistent UI is the menu bar item.
@main
struct BuildInspectorApp: App {
    @StateObject private var engine = InspectorEngine()

    var body: some Scene {
        MenuBarExtra("Build Inspector", systemImage: "text.magnifyingglass") {
            MenuBarView(engine: engine)
        }
        .menuBarExtraStyle(.menu)

        Window("Project Roots", id: "settings") {
            SettingsView(engine: engine)
        }
        .windowResizability(.contentSize)

        Window("Mock Mode", id: "mock") {
            MockModeView(engine: engine)
        }
        .windowResizability(.contentSize)

        Window("Debug", id: "debug") {
            DebugWindowView(engine: engine)
        }
        .windowResizability(.contentSize)

        Window("About Build Inspector", id: "about") {
            AboutView()
        }
        .windowResizability(.contentSize)
    }
}
