import SwiftUI

/// Development/debug window. Not part of the product surface — exists to
/// make Finder hit-testing and classification debuggable during
/// development, per spec. Always available behind the "Debug Window…"
/// menu item; not hidden behind a build flag for v0 since the app itself
/// is a development-stage prototype.
struct DebugWindowView: View {
    @ObservedObject var engine: InspectorEngine

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                group("Hovered path") {
                    Text(engine.lastRawHoverPath ?? "(none)")
                        .font(.system(.body, design: .monospaced))
                }

                if let node = engine.currentNode {
                    group("Detected project") {
                        Text(node.projectName ?? "(none)")
                    }
                    group("Detected framework") {
                        Text(node.framework.rawValue)
                    }
                    group("Classification") {
                        Text("\(node.role) — \(node.kind.rawValue)")
                    }
                    group("Confidence") {
                        Text(node.confidence.rawValue)
                    }
                    group("Route") {
                        Text(node.route ?? "(n/a)")
                    }
                    group("Git state") {
                        Text(node.gitState.rawValue)
                    }
                }

                group("Evidence") {
                    if engine.lastEvidence.isEmpty {
                        Text("(none)").foregroundStyle(.secondary)
                    } else {
                        ForEach(engine.lastEvidence, id: \.self) { line in
                            Text("• \(line)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                group("Inspector Mode") {
                    Text(engine.isInspectorModeOn ? "ON" : "OFF")
                }
                group("Accessibility permission") {
                    Text(engine.permissionManager.isTrusted ? "Granted" : "Not granted")
                }
            }
            .padding()
        }
        .frame(width: 460, height: 520)
    }

    private func group<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title.uppercased())
                .font(.caption2.weight(.bold))
                .foregroundStyle(.tertiary)
            content()
        }
    }
}
