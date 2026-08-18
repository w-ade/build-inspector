import Foundation

/// A user-configured directory that Build Inspector is allowed to analyze.
///
/// Build Inspector never inspects the whole filesystem by default. It only
/// activates inside these configured roots (e.g. `~/Projects`,
/// `~/Developer`, `~/Workshop`).
struct ProjectRoot: Codable, Identifiable, Hashable {
    var id: String { path }
    var path: String

    var displayName: String {
        (path as NSString).lastPathComponent
    }

    var expandedURL: URL {
        URL(fileURLWithPath: (path as NSString).expandingTildeInPath)
    }

    /// Whether `candidate` lies inside this root.
    func contains(_ candidate: String) -> Bool {
        let rootPath = expandedURL.standardizedFileURL.path
        let candidatePath = URL(fileURLWithPath: candidate).standardizedFileURL.path
        return candidatePath == rootPath || candidatePath.hasPrefix(rootPath + "/")
    }

    static let defaultSeedRoots: [ProjectRoot] = [
        ProjectRoot(path: "~/Projects")
    ]
}

/// Persists configured project roots via UserDefaults. No account system, no
/// cloud sync — this is local-only, per DECISIONS.md.
@MainActor
final class ProjectRootStore: ObservableObject {
    @Published var roots: [ProjectRoot] {
        didSet { persist() }
    }

    private let defaultsKey = "com.goodinternet.buildinspector.projectRoots"

    init() {
        if let data = UserDefaults.standard.data(forKey: defaultsKey),
           let decoded = try? JSONDecoder().decode([ProjectRoot].self, from: data),
           !decoded.isEmpty {
            self.roots = decoded
        } else {
            self.roots = ProjectRoot.defaultSeedRoots
        }
    }

    func add(_ path: String) {
        guard !roots.contains(where: { $0.path == path }) else { return }
        roots.append(ProjectRoot(path: path))
    }

    func remove(_ root: ProjectRoot) {
        roots.removeAll { $0.id == root.id }
    }

    /// Returns the first configured root that contains `path`, if any.
    func owningRoot(for path: String) -> ProjectRoot? {
        roots.first { $0.contains(path) }
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(roots) else { return }
        UserDefaults.standard.set(data, forKey: defaultsKey)
    }
}
