import Foundation

/// Confidence describes how sure Build Inspector is about an explanation.
///
/// Core principle: Build Inspector should prefer admitting uncertainty over
/// confidently explaining something incorrectly. Never invent an explanation
/// just to fill this in as `.verified`.
enum Confidence: String, Codable, CaseIterable {
    /// Directly determined from filesystem structure, file contents, strong
    /// framework convention, package/config files, route structure, git
    /// state, or known project documentation.
    case verified = "Verified"
    /// Strongly suggested by convention or surrounding code but not directly
    /// proven.
    case inferred = "Inferred"
    /// Insufficient evidence. This is the safe default.
    case unverified = "Unverified"
}

/// Whether the hovered filesystem item is a file or a directory.
enum NodeKind: String, Codable {
    case file
    case directory
}

/// Git status for a single path, read via `git status --porcelain`.
/// This is intentionally coarse — Build Inspector never runs Git commands
/// that mutate state, and never lets Git status dominate the explanation
/// card.
enum GitState: String, Codable {
    case clean = "Clean"
    case modified = "Modified"
    case untracked = "Untracked"
    case ignored = "Ignored"
    case staged = "Staged"
    case deleted = "Deleted"
    case renamed = "Renamed"
    case notARepo = "Not a repository"
    case unknown = "Unknown"
}

/// Frameworks Build Inspector knows how to reason about. v0 focuses on the
/// Node/React/Next.js ecosystem; the analyzer is architected so more cases
/// can be added without rewriting the classifier.
enum FrameworkKind: String, Codable {
    case nextjs = "Next.js"
    case react = "React"
    case node = "Node"
    case swiftPackage = "Swift Package"
    case xcodeProject = "Xcode Project"
    case unknown = "Unknown"
}

/// A single related path surfaced alongside the primary explanation, e.g.
/// pointing from a page route to its matching API route. Related-path
/// analysis is intentionally conservative — only surfaced when there is
/// clear naming evidence.
struct RelatedPath: Codable, Hashable, Identifiable {
    var id: String { path }
    let path: String
    let relationship: String
}

/// `ProjectNode` is the shared analysis result for a single filesystem item.
///
/// This shape is deliberately framework-agnostic and UI-agnostic so it can
/// eventually be reused by Build Explorer and SLUJ. Build Inspector's macOS
/// UI (menu bar, floating panel, settings) should only ever consume this
/// type — it should never reach into raw filesystem or Accessibility state
/// directly.
struct ProjectNode: Codable, Identifiable, Hashable {
    var id: String { path }

    /// Absolute filesystem path.
    let path: String
    /// Display name (last path component).
    let name: String
    /// File or directory.
    let kind: NodeKind
    /// Short role label, e.g. "Application code", "App Router", "Configuration / dependencies".
    let role: String
    /// One-to-three sentence plain-language description.
    let description: String
    /// Framework-specific meaning, if any (e.g. "App Router" only makes sense inside Next.js).
    let frameworkMeaning: String?
    /// Resolved route, if this item is a Next.js page or API route (e.g. "/about", "/api/example").
    let route: String?
    /// Conservatively-derived related paths.
    let relatedPaths: [RelatedPath]
    /// Git status of this path, if determinable.
    let gitState: GitState
    /// Confidence in this explanation as a whole.
    let confidence: Confidence
    /// Short evidence trail explaining *why* this confidence was assigned.
    /// Shown in the debug window, not the floating card.
    let evidence: [String]

    /// Project this node belongs to (root directory name), if a project root
    /// / project marker was identified.
    let projectName: String?
    /// Framework detected for the owning project.
    let framework: FrameworkKind
}
