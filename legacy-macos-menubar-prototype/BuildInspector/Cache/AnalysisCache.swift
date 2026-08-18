import Foundation

/// A minimal two-tier cache so Inspector Mode doesn't re-walk and re-parse
/// the filesystem on every pointer move.
///
/// v0 invalidation is simple: entries expire after `ttl`. A future version
/// can invalidate on filesystem modification instead (see ARCHITECTURE.md).
final class AnalysisCache {
    static let shared = AnalysisCache()

    private struct Entry {
        let node: ProjectNode
        let timestamp: Date
    }

    private var storage: [String: Entry] = [:]
    private let ttl: TimeInterval = 30
    private let lock = NSLock()

    func node(for path: String) -> ProjectNode? {
        lock.lock()
        defer { lock.unlock() }
        guard let entry = storage[path] else { return nil }
        guard Date().timeIntervalSince(entry.timestamp) < ttl else {
            storage.removeValue(forKey: path)
            return nil
        }
        return entry.node
    }

    func store(_ node: ProjectNode) {
        lock.lock()
        defer { lock.unlock() }
        storage[node.path] = Entry(node: node, timestamp: Date())
    }

    func clear() {
        lock.lock()
        defer { lock.unlock() }
        storage.removeAll()
    }
}
