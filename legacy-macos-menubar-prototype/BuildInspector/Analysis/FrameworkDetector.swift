import Foundation

/// Detects the framework a project uses. v0 reads `package.json` for the
/// Node/React/Next.js family. Framework metadata drives explanation rules —
/// explanations are not hardcoded per-framework in the classifier.
enum FrameworkDetector {
    struct Result {
        let framework: FrameworkKind
        let evidence: [String]
    }

    static func detect(projectDirectory: String) -> Result {
        let fm = FileManager.default
        let packageJSONPath = (projectDirectory as NSString).appendingPathComponent("package.json")

        if fm.fileExists(atPath: packageJSONPath),
           let data = fm.contents(atPath: packageJSONPath),
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            var deps: [String: Any] = [:]
            if let d = json["dependencies"] as? [String: Any] { deps.merge(d) { a, _ in a } }
            if let d = json["devDependencies"] as? [String: Any] { deps.merge(d) { a, _ in a } }

            if deps["next"] != nil {
                return Result(framework: .nextjs, evidence: ["package.json dependencies contain \"next\""])
            }
            if deps["react"] != nil {
                return Result(framework: .react, evidence: ["package.json dependencies contain \"react\" (no \"next\")"])
            }
            return Result(framework: .node, evidence: ["package.json present, no recognized UI framework dependency"])
        }

        if fm.fileExists(atPath: (projectDirectory as NSString).appendingPathComponent("Package.swift")) {
            return Result(framework: .swiftPackage, evidence: ["Package.swift present"])
        }

        if let contents = try? fm.contentsOfDirectory(atPath: projectDirectory),
           contents.contains(where: { $0.hasSuffix(".xcodeproj") || $0.hasSuffix(".xcworkspace") }) {
            return Result(framework: .xcodeProject, evidence: ["*.xcodeproj or *.xcworkspace present"])
        }

        return Result(framework: .unknown, evidence: ["No recognized framework marker found"])
    }
}
