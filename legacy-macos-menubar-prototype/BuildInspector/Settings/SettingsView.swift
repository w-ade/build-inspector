import SwiftUI

/// Minimal Settings window: General, Project Roots, Permissions.
/// No account system, no cloud sync, no analytics.
struct SettingsView: View {
    @ObservedObject var engine: InspectorEngine
    @State private var newRootPath: String = ""

    var body: some View {
        TabView {
            generalTab
                .tabItem { Label("General", systemImage: "gearshape") }
            rootsTab
                .tabItem { Label("Project Roots", systemImage: "folder") }
            permissionsTab
                .tabItem { Label("Permissions", systemImage: "lock.shield") }
        }
        .frame(width: 420, height: 320)
    }

    private var generalTab: some View {
        Form {
            LaunchAtLoginToggle()
            Slider(value: $engine.hoverDelayMillis, in: 150...1200, step: 50) {
                Text("Hover delay: \(Int(engine.hoverDelayMillis)) ms")
            }
            Toggle("Show confidence state", isOn: $engine.showConfidence)
        }
        .padding()
    }

    private var rootsTab: some View {
        VStack(alignment: .leading, spacing: 8) {
            List {
                ForEach(engine.projectRootStore.roots) { root in
                    HStack {
                        Text(root.path)
                        Spacer()
                        Button(role: .destructive) {
                            engine.projectRootStore.remove(root)
                        } label: {
                            Image(systemName: "minus.circle")
                        }
                        .buttonStyle(.borderless)
                    }
                }
            }
            HStack {
                TextField("~/Projects", text: $newRootPath)
                Button("Add") {
                    guard !newRootPath.isEmpty else { return }
                    engine.projectRootStore.add(newRootPath)
                    newRootPath = ""
                }
            }
            Text("Build Inspector only explains files inside these directories.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
    }

    private var permissionsTab: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Circle()
                    .fill(engine.permissionManager.isTrusted ? .green : .red)
                    .frame(width: 8, height: 8)
                Text(engine.permissionManager.isTrusted ? "Accessibility permission granted" : "Accessibility permission not granted")
            }
            Text("Build Inspector needs Accessibility permission to detect which file or folder is under your pointer in Finder. It never reads keystrokes, never edits anything, and only resolves hover locations while Inspector Mode is ON.")
                .font(.callout)
                .foregroundStyle(.secondary)
            HStack {
                Button("Request Permission") { engine.permissionManager.requestPermission() }
                Button("Open System Settings…") { engine.permissionManager.openSystemSettings() }
                Button("Refresh Status") { engine.permissionManager.refreshStatus() }
            }
        }
        .padding()
    }
}

/// Thin wrapper around SMAppService for "launch at login".
struct LaunchAtLoginToggle: View {
    @AppStorage("com.goodinternet.buildinspector.launchAtLogin") private var launchAtLogin = false

    var body: some View {
        Toggle("Launch at login", isOn: $launchAtLogin)
            .onChange(of: launchAtLogin) { _, newValue in
                LaunchAtLogin.setEnabled(newValue)
            }
    }
}
