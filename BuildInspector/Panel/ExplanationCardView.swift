import SwiftUI

/// The compact explanation card shown in the floating panel.
///
/// Visual direction: macOS inspector / Finder / Spotlight — not a SaaS
/// dashboard or chat bubble. System typography, restrained chrome,
/// information-first.
struct ExplanationCardView: View {
    let node: ProjectNode
    let showConfidence: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(node.name)
                .font(.system(.headline, design: .monospaced))
                .lineLimit(1)

            Text(node.role)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)

            Text(node.description)
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            if let route = node.route {
                Divider()
                labeledRow(label: "Route", value: route)
            }

            if let projectName = node.projectName {
                Divider()
                labeledRow(label: "Project", value: projectName)
                labeledRow(label: "Framework", value: node.framework.rawValue)
            }

            if node.gitState != .notARepo && node.gitState != .unknown {
                labeledRow(label: "Git", value: node.gitState.rawValue)
            }

            if !node.relatedPaths.isEmpty, let related = node.relatedPaths.first {
                Divider()
                Text("Related: \((related.path as NSString).lastPathComponent)")
                    .font(.caption.weight(.medium))
                Text(related.relationship)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            if showConfidence {
                Divider()
                HStack(spacing: 4) {
                    Circle()
                        .fill(confidenceColor)
                        .frame(width: 6, height: 6)
                    Text(node.confidence.rawValue)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(confidenceColor)
                }
            }
        }
        .padding(12)
        .frame(width: 260, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08))
        )
        .shadow(color: .black.opacity(0.18), radius: 14, x: 0, y: 6)
    }

    private func labeledRow(label: String, value: String) -> some View {
        HStack(spacing: 4) {
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.caption)
        }
    }

    private var confidenceColor: Color {
        switch node.confidence {
        case .verified: return .green
        case .inferred: return .orange
        case .unverified: return .secondary
        }
    }
}
