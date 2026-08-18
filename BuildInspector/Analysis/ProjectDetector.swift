import Foundation

/// Walks upward from a hovered path to find the nearest project root marker.
///
/// v0 markers focus on Node/Next.js/React but the list is intentionally easy
/// to extend (Package.swift, .xcodeproj, Cargo.toml, pyproject.toml are
/// already recognized so other framework detectors can be added later
/// without touching this walker).
enum ProjectDetector {
    static let markerFiles: [String] = [
        "package.json",
        "Package.swift",
        "Cargo.toml",
        "pyproject.toml",
        ".git"
    ]

    static let markerDirSuffixes: [String] = [
        ".xcodeproj",
        ".xcworkspace"
    ]

    struct Result {
        let projectDirectory: String
        let projectName: String
        let markersFound: [String]
    }

    /// Walk upward from `path` (inclusive of its containing directory),
    /// stopping at `boundary` (a configured project root), looking for the
    /// nearest directory that contains a recognizable project marker.
    static func detectProject(from path: String, boundary: String) -> Result? {
        let fm = FileManager.default
        var current = URL(fileURLWithPath: path).standardizedFileURL
        let boundaryURL = URL(fileURLWithPath: boundary).standardizedFileURL

        // If `path` is a file, start the walk at its containing directory.
        var isDir: ObjCBool = false
        if fm.fileExists(atPath: current.path, isDirectory: &isDir), !isDir.boolValue {
            current = current.deletingLastPathComponent()
        }

        while true {
            var markers: [String] = []
            for marker in markerFiles {
                if fm.fileExists(atPath: current.appendingPathComponent(marker).path) {
                    markers.append(marker)
                }
            }
            if let contents = try? fm.contentsOfDirectory(atPath: current.path) {
                for entry in contents where markerDirSuffixes.contains(where: { entry.hasSuffix($0) }) {
                    markers.append(entry)
                }
            }
            if !markers.isEmpty {
                return Result(
                    projectDirectory: current.path,
                    projectName: current.lastPathComponent,
                    markersFound: markers
                )
            }

            if current.path == boundaryURL.path || current.path == "/" {
                break
            }
            current = current.deletingLastPathComponent()
        }
        return nil
    }
}
