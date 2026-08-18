import Foundation

/// Reads Git status for a single path via `git status --porcelain`.
///
/// Read-only. Build Inspector never runs a Git command that can mutate
/// repository state (no add, commit, checkout, reset, clean, etc).
enum GitStateReader {
    static func repoRoot(for path: String) -> String? {
        guard let output = run(["rev-parse", "--show-toplevel"], cwd: containingDirectory(path)) else { return nil }
        let trimmed = output.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    static func state(for path: String) -> GitState {
        guard let root = repoRoot(for: path) else { return .notARepo }
        guard let relative = relativePath(of: path, to: root) else { return .unknown }

        guard let output = run(["status", "--porcelain=v1", "--ignored", "--", relative], cwd: root) else {
            return .unknown
        }

        guard let line = output.split(separator: "\n").first(where: { $0.hasSuffix(relative) || $0.contains(relative) }) else {
            // No status line means it's tracked and unchanged.
            return .clean
        }

        let code = line.prefix(2)
        switch true {
        case code.contains("!"): return .ignored
        case code.contains("?"): return .untracked
        case code.contains("D"): return .deleted
        case code.contains("R"): return .renamed
        case code.hasPrefix(" ") && code.contains("M"): return .modified
        case code.first != " " && code.first != "?": return .staged
        default: return .modified
        }
    }

    private static func containingDirectory(_ path: String) -> String {
        var isDir: ObjCBool = false
        if FileManager.default.fileExists(atPath: path, isDirectory: &isDir), isDir.boolValue {
            return path
        }
        return (path as NSString).deletingLastPathComponent
    }

    private static func relativePath(of path: String, to root: String) -> String? {
        let pathURL = URL(fileURLWithPath: path).standardizedFileURL
        let rootURL = URL(fileURLWithPath: root).standardizedFileURL
        guard pathURL.path.hasPrefix(rootURL.path) else { return nil }
        var relative = String(pathURL.path.dropFirst(rootURL.path.count))
        if relative.hasPrefix("/") { relative.removeFirst() }
        return relative
    }

    private static func run(_ arguments: [String], cwd: String) -> String? {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/git")
        process.arguments = arguments
        process.currentDirectoryURL = URL(fileURLWithPath: cwd)
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = Pipe()
        do {
            try process.run()
        } catch {
            return nil
        }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        guard process.terminationStatus == 0 else { return nil }
        return String(data: data, encoding: .utf8)
    }
}
