import Foundation

/// Recognizes Next.js App Router conventions.
///
/// This is deliberately narrow: it only claims a route when the file is a
/// `page.tsx`/`page.ts`/`page.jsx`/`page.js` or `route.ts`/`route.js` inside
/// `app/` (or `src/app/`), and it never conflates a route group `(group)`
/// or parallel route `@slot` with an actual URL segment.
enum RouteAnalyzer {
    struct Result {
        let route: String
        let kind: String // "Page Route" or "API Route"
        let segmentNotes: [String]
    }

    static let pageFileNames: Set<String> = ["page.tsx", "page.ts", "page.jsx", "page.js"]
    static let routeFileNames: Set<String> = ["route.ts", "route.js"]

    /// `relativePath` is relative to the project root, e.g.
    /// "src/app/about/page.tsx" or "src/app/api/example/route.ts".
    static func analyze(relativePath: String) -> Result? {
        let components = relativePath.split(separator: "/").map(String.init)
        guard let appIndex = components.firstIndex(of: "app") else { return nil }
        let fileName = components.last ?? ""
        let isPage = pageFileNames.contains(fileName)
        let isRoute = routeFileNames.contains(fileName)
        guard isPage || isRoute else { return nil }

        // Segments between "app/" and the filename.
        let segments = components[(appIndex + 1)..<(components.count - 1)]
        var urlParts: [String] = []
        var notes: [String] = []

        for segment in segments {
            if segment.hasPrefix("(") && segment.hasSuffix(")") {
                notes.append("\"\(segment)\" is a Route Group — organizational only, does not appear in the URL.")
                continue
            }
            if segment.hasPrefix("@") {
                notes.append("\"\(segment)\" is a Parallel Route slot — does not appear in the URL as a literal segment.")
                continue
            }
            if segment.hasPrefix("[") && segment.hasSuffix("]") {
                notes.append("\"\(segment)\" is a Dynamic Route segment.")
                urlParts.append(segment)
                continue
            }
            urlParts.append(segment)
        }

        let route = "/" + urlParts.joined(separator: "/")

        if isRoute {
            return Result(route: route, kind: "API Route", segmentNotes: notes)
        } else {
            return Result(route: route, kind: "Page Route", segmentNotes: notes)
        }
    }
}
