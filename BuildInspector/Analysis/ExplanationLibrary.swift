import Foundation

/// A single high-confidence, hand-authored explanation entry.
struct ExplanationEntry {
    let role: String
    let description: String
    let confidence: Confidence
}

/// The v0 explanation vocabulary for common web/Node projects.
///
/// This is intentionally small and hand-verified. Anything not in this
/// table (and not handled by `RouteAnalyzer`) falls through to an
/// `.unverified` generic explanation — never a guess dressed up as fact.
enum ExplanationLibrary {
    /// Keyed by path relative to the project root, using forward slashes,
    /// with directories ending in "/". Matching is exact against the
    /// relative path's known conventional names, not the whole tree.
    static let byRelativeName: [String: ExplanationEntry] = [
        "src/": ExplanationEntry(
            role: "Application code",
            description: "Main source directory for this project.",
            confidence: .verified
        ),
        "src/app/": ExplanationEntry(
            role: "App Router",
            description: "Defines the routing structure for a Next.js App Router project. Folders containing page.tsx generally become browser-accessible routes.",
            confidence: .verified
        ),
        "src/components/": ExplanationEntry(
            role: "UI Components",
            description: "Reusable interface pieces shared across pages and features.",
            confidence: .verified
        ),
        "src/data/": ExplanationEntry(
            role: "Application Data",
            description: "Static or structured data used by the application.",
            confidence: .inferred
        ),
        "src/hooks/": ExplanationEntry(
            role: "React Hooks",
            description: "Custom React hooks encapsulating reusable stateful logic.",
            confidence: .verified
        ),
        "src/lib/": ExplanationEntry(
            role: "Application Utilities",
            description: "Shared helper functions and non-UI application logic.",
            confidence: .inferred
        ),
        "src/styles/": ExplanationEntry(
            role: "Styles",
            description: "Stylesheets and styling utilities for the application.",
            confidence: .inferred
        ),
        "src/types/": ExplanationEntry(
            role: "Type Definitions",
            description: "Shared TypeScript type and interface definitions.",
            confidence: .inferred
        ),
        "public/": ExplanationEntry(
            role: "Public Assets",
            description: "Static files served as-is (images, icons, fonts) without processing.",
            confidence: .verified
        ),
        "scripts/": ExplanationEntry(
            role: "Scripts",
            description: "Standalone scripts for build, maintenance, or automation tasks — not part of the shipped application.",
            confidence: .inferred
        ),
        "docs/": ExplanationEntry(
            role: "Documentation",
            description: "Project documentation not shipped as part of the application.",
            confidence: .verified
        ),
        "experiments/": ExplanationEntry(
            role: "Experimental / exploratory",
            description: "Exploratory work not necessarily part of the production application.",
            confidence: .inferred
        ),
        "archive/": ExplanationEntry(
            role: "Historical / inactive",
            description: "Retained for reference; not part of the active codebase.",
            confidence: .inferred
        ),
        ".env": ExplanationEntry(
            role: "Environment configuration",
            description: "Local environment variables. Typically not committed to version control.",
            confidence: .verified
        ),
        ".env.example": ExplanationEntry(
            role: "Environment template",
            description: "Documents the environment variables the project expects, without real values.",
            confidence: .verified
        ),
        "package.json": ExplanationEntry(
            role: "Configuration / dependencies",
            description: "Defines the Node/npm package, project scripts, and dependencies.",
            confidence: .verified
        ),
        "README.md": ExplanationEntry(
            role: "Project context",
            description: "Human-oriented overview of what this project is and how to work with it.",
            confidence: .verified
        ),
        "AGENTS.md": ExplanationEntry(
            role: "Agent instructions",
            description: "Instructions for AI coding agents working in this repository.",
            confidence: .verified
        ),
        "CHANGELOG.md": ExplanationEntry(
            role: "Project history",
            description: "Chronological record of notable changes to the project.",
            confidence: .verified
        ),
        "DECISIONS.md": ExplanationEntry(
            role: "Project decisions",
            description: "Record of notable decisions made about the project and why.",
            confidence: .verified
        )
    ]

    static func lookup(relativePath: String, isDirectory: Bool) -> ExplanationEntry? {
        let key = isDirectory ? (relativePath.hasSuffix("/") ? relativePath : relativePath + "/") : relativePath
        return byRelativeName[key]
    }
}
