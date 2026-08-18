import SwiftUI

/// Minimal "About" window. No account system, no analytics.
struct AboutView: View {
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "text.magnifyingglass")
                .font(.system(size: 36))
                .foregroundStyle(.secondary)
            Text("Build Inspector")
                .font(.title2.weight(.semibold))
            Text("Explain project files and folders directly where they live on your Mac.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Text("The ambient macOS companion to Build Explorer. This is a project-literacy layer — not a file manager, not a Finder replacement.")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .frame(width: 320, height: 240)
    }
}
