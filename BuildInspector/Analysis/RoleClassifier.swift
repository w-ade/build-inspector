import Foundation

/// Ties project detection, framework detection, the explanation library,
/// and route awareness together into a single `ProjectNode`.
///
/// This is the one place that decides what confidence level an explanation
/// gets. Every path through this function must be able to justify its
/// confidence with concrete evidence — see `ProjectNode.evidence`.
enum RoleClassifier {
    static func classify(path: String, projectRoots: [ProjectRoot]) -> ProjectNode? {
        guard let owningRoot = projectRoots.first(where: { $0.contains(path) }) else {
            // Outside all configured project roots — Build Inspector must
            // not explain anything here.
            return nil
        }

        let fm = FileManager.default
        var isDirFlag: ObjCBool = false
        guard fm.fileExists(atPath: path, isDirectory: &isDirFlag) else { return nil }
        let isDirectory = isDirFlag.boolValue
        let name = (path as NSString).lastPathComponent

        var evidence: [String] = []

        let projectResult = ProjectDetector.detectProject(from: path, boundary: owningRoot.expandedURL.path)
        let projectDirectory = projectResult?.projectDirectory ?? owningRoot.expandedURL.path
        let projectName = projectResult?.projectName
        if let projectResult {
            evidence.append("Project root identified at \(projectResult.projectDirectory) via marker(s): \(projectResult.markersFound.joined(separator: ", "))")
        } else {
            evidence.append("No project marker (.git, package.json, Package.swift, .xcodeproj, ...) found between this path and the configured root \(owningRoot.path).")
        }

        let frameworkResult = FrameworkDetector.detect(projectDirectory: projectDirectory)
        evidence.append(contentsOf: frameworkResult.evidence)

        let relativePath = relativePath(of: path, from: projectDirectory)

        // 1. Route awareness (Next.js) takes priority when it matches.
        if frameworkResult.framework == .nextjs, let route = RouteAnalyzer.analyze(relativePath: relativePath) {
            evidence.append("Matched Next.js App Router convention for \(relativePath)")
            evidence.append(contentsOf: route.segmentNotes)
            let description = route.kind == "Page Route"
                ? "This file defines a page in the Next.js App Router. Its route is \(route.route)."
                : "This file defines a Route Handler (API endpoint) in the Next.js App Router. Its route is \(route.route)."
            return ProjectNode(
                path: path,
                name: name,
                kind: isDirectory ? .directory : .file,
                role: route.kind,
                description: description,
                frameworkMeaning: "App Router convention",
                route: route.route,
                relatedPaths: relatedPaths(relativePath: relativePath, projectDirectory: projectDirectory),
                gitState: GitStateReader.state(for: path),
                confidence: .verified,
                evidence: evidence,
                projectName: projectName,
                framework: frameworkResult.framework
            )
        }

        // 2. Known vocabulary lookup.
        if let entry = ExplanationLibrary.lookup(relativePath: relativePath, isDirectory: isDirectory) {
            evidence.append("Matched known vocabulary entry for \"\(relativePath)\"")
            return ProjectNode(
                path: path,
                name: name,
                kind: isDirectory ? .directory : .file,
                role: entry.role,
                description: contextualize(entry.description, framework: frameworkResult.framework),
                frameworkMeaning: frameworkMeaning(for: relativePath, framework: frameworkResult.framework),
                route: nil,
                relatedPaths: relatedPaths(relativePath: relativePath, projectDirectory: projectDirectory),
                gitState: GitStateReader.state(for: path),
                confidence: entry.confidence,
                evidence: evidence,
                projectName: projectName,
                framework: frameworkResult.framework
            )
        }

        // 3. Fall through: honest "unknown" rather than a guess.
        evidence.append("No route convention or vocabulary entry matched \"\(relativePath)\" — reporting as unverified.")
        return ProjectNode(
            path: path,
            name: name,
            kind: isDirectory ? .directory : .file,
            role: genericRole(name: name, isDirectory: isDirectory),
            description: genericDescription(name: name, isDirectory: isDirectory),
            frameworkMeaning: nil,
            route: nil,
            relatedPaths: [],
            gitState: GitStateReader.state(for: path),
            confidence: .unverified,
            evidence: evidence,
            projectName: projectName,
            framework: frameworkResult.framework
        )
    }

    // MARK: - Helpers

    private static func relativePath(of path: String, from projectDirectory: String) -> String {
        let pathURL = URL(fileURLWithPath: path).standardizedFileURL
        let rootURL = URL(fileURLWithPath: projectDirectory).standardizedFileURL
        guard pathURL.path.hasPrefix(rootURL.path) else { return pathURL.lastPathComponent }
        var relative = String(pathURL.path.dropFirst(rootURL.path.count))
        if relative.hasPrefix("/") { relative.removeFirst() }
        return relative
    }

    private static func contextualize(_ description: String, framework: FrameworkKind) -> String {
        guard framework == .nextjs else { return description }
        if description.hasSuffix(".") {
            return description + " In this Next.js application it contains the routes, reusable UI, application data, shared logic, styles, and type definitions that make up the product."
        }
        return description
    }

    private static func frameworkMeaning(for relativePath: String, framework: FrameworkKind) -> String? {
        guard relativePath == "src/app/" || relativePath == "src/app" else { return nil }
        return framework == .nextjs ? "App Router" : nil
    }

    /// Conservative related-path detection: only surfaces a match when a
    /// sibling "api/<same-name>" directory exists alongside a page-ish
    /// directory of the same name, which is a strong, unambiguous signal.
    private static func relatedPaths(relativePath: String, projectDirectory: String) -> [RelatedPath] {
        guard relativePath.hasSuffix("/") || !relativePath.contains(".") else { return [] }
        let trimmed = relativePath.hasSuffix("/") ? String(relativePath.dropLast()) : relativePath
        let components = trimmed.split(separator: "/").map(String.init)
        guard let last = components.last, last != "api" else { return [] }

        // Build the mirrored path: .../app/api/<last>
        guard let appIndex = components.firstIndex(of: "app") else { return [] }
        var apiComponents = Array(components[0...appIndex])
        apiComponents.append("api")
        apiComponents.append(last)
        let candidateRelative = apiComponents.joined(separator: "/")
        let candidateAbsolute = (projectDirectory as NSString).appendingPathComponent(candidateRelative)

        var isDir: ObjCBool = false
        guard FileManager.default.fileExists(atPath: candidateAbsolute, isDirectory: &isDir), isDir.boolValue else {
            return []
        }
        return [
            RelatedPath(
                path: candidateAbsolute,
                relationship: "These share the \"\(last)\" concept but serve different layers. One renders the page; the other handles server/API behavior."
            )
        ]
    }

    private static func genericRole(name: String, isDirectory: Bool) -> String {
        if isDirectory { return "Directory" }
        let ext = (name as NSString).pathExtension.lowercased()
        switch ext {
        case "ts", "tsx": return "TypeScript source"
        case "js", "jsx": return "JavaScript source"
        case "swift": return "Swift source"
        case "json": return "JSON data / configuration"
        case "md": return "Markdown document"
        default: return ext.isEmpty ? "File" : "\(ext.uppercased()) file"
        }
    }

    private static func genericDescription(name: String, isDirectory: Bool) -> String {
        if isDirectory {
            return "This is a directory inside the project, but its specific purpose has not been verified."
        }
        let ext = (name as NSString).pathExtension.lowercased()
        let kindPhrase: String
        switch ext {
        case "ts", "tsx": kindPhrase = "a TypeScript file"
        case "js", "jsx": kindPhrase = "a JavaScript file"
        case "swift": kindPhrase = "a Swift file"
        default: kindPhrase = ext.isEmpty ? "a file" : "a .\(ext) file"
        }
        return "This is \(kindPhrase) inside the project, but its project-specific purpose has not been verified."
    }
}
