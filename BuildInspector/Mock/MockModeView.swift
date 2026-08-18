import SwiftUI
import AppKit

/// Mock/test mode: simulate hovering known paths inside a chosen local
/// project without relying on real Finder Accessibility hit-testing.
///
/// This exists specifically so the explanation model, card UI, confidence
/// labels, and panel positioning can be verified before Finder hover
/// integration is fully reliable.
struct MockModeView: View {
    @ObservedObject var engine: InspectorEngine
    @State private var projectPath: String = ""
    @State private var selectedRelativePath: String = "src/"

    private let suggestedRelativePaths = [
        "src/", "src/app/", "src/app/page.tsx", "src/app/about/page.tsx",
        "src/app/api/example/route.ts", "src/components/", "package.json",
        "README.md", "some-unknown-file.ts"
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Mock Mode")
                .font(.title3.weight(.semibold))
            Text("Choose a local project and simulate hovering a path inside it. Verifies the explanation model without real Finder hover.")
                .font(.callout)
                .foregroundStyle(.secondary)

            HStack {
                TextField("/absolute/path/to/project", text: $projectPath)
                Button("Choose…") { chooseProject() }
            }

            Picker("Simulated path", selection: $selectedRelativePath) {
                ForEach(suggestedRelativePaths, id: \.self) { Text($0) }
            }

            HStack {
                Button("Simulate Hover") { simulateHover() }
                    .disabled(projectPath.isEmpty)
                Button("Simulate Hover End") { engine.simulateHoverEnd() }
            }

            if let node = engine.currentNode {
                ExplanationCardView(node: node, showConfidence: engine.showConfidence)
            } else {
                Text("No explanation currently shown.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding()
        .frame(width: 380, height: 480)
        .onAppear {
            engine.isMockMode = true
            if projectPath.isEmpty, let first = engine.projectRootStore.roots.first {
                projectPath = first.expandedURL.path
            }
        }
    }

    private func chooseProject() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        if panel.runModal() == .OK, let url = panel.url {
            projectPath = url.path
            if !engine.projectRootStore.roots.contains(where: { $0.contains(url.path) }) {
                engine.projectRootStore.add(url.path)
            }
        }
    }

    private func simulateHover() {
        let fullPath = (projectPath as NSString).appendingPathComponent(selectedRelativePath)
        let candidate = FileManager.default.fileExists(atPath: fullPath) ? fullPath : projectPath
        engine.simulateHover(path: candidate)
    }
}
