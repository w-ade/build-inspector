import XCTest
@testable import BuildInspector

/// Basic tests exercising the analysis model against a synthetic fixture
/// tree. These do not touch Finder or Accessibility — they validate the
/// classification logic in isolation, mirroring what Mock Mode exercises
/// interactively.
final class RoleClassifierTests: XCTestCase {
    var tempDir: URL!

    override func setUpWithError() throws {
        tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("BuildInspectorTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)

        let packageJSON = """
        { "name": "fixture", "dependencies": { "next": "14.0.0", "react": "18.0.0" } }
        """
        try packageJSON.write(to: tempDir.appendingPathComponent("package.json"), atomically: true, encoding: .utf8)

        let srcApp = tempDir.appendingPathComponent("src/app")
        try FileManager.default.createDirectory(at: srcApp, withIntermediateDirectories: true)
        try "export default function Page() {}".write(
            to: srcApp.appendingPathComponent("page.tsx"), atomically: true, encoding: .utf8
        )

        let aboutDir = srcApp.appendingPathComponent("about")
        try FileManager.default.createDirectory(at: aboutDir, withIntermediateDirectories: true)
        try "export default function About() {}".write(
            to: aboutDir.appendingPathComponent("page.tsx"), atomically: true, encoding: .utf8
        )

        try "weird content".write(
            to: tempDir.appendingPathComponent("some-unknown-file.ts"), atomically: true, encoding: .utf8
        )
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: tempDir)
    }

    private var roots: [ProjectRoot] {
        [ProjectRoot(path: tempDir.path)]
    }

    func testSrcAppIsClassifiedAsAppRouter() throws {
        let path = tempDir.appendingPathComponent("src/app").path
        let node = RoleClassifier.classify(path: path, projectRoots: roots)
        XCTAssertEqual(node?.role, "App Router")
        XCTAssertEqual(node?.confidence, .verified)
    }

    func testRootPageResolvesToSlashRoute() throws {
        let path = tempDir.appendingPathComponent("src/app/page.tsx").path
        let node = RoleClassifier.classify(path: path, projectRoots: roots)
        XCTAssertEqual(node?.route, "/")
        XCTAssertEqual(node?.role, "Page Route")
    }

    func testAboutPageResolvesToAboutRoute() throws {
        let path = tempDir.appendingPathComponent("src/app/about/page.tsx").path
        let node = RoleClassifier.classify(path: path, projectRoots: roots)
        XCTAssertEqual(node?.route, "/about")
    }

    func testUnknownFileIsUnverified() throws {
        let path = tempDir.appendingPathComponent("some-unknown-file.ts").path
        let node = RoleClassifier.classify(path: path, projectRoots: roots)
        XCTAssertEqual(node?.confidence, .unverified)
    }

    func testPathOutsideProjectRootsReturnsNil() throws {
        let node = RoleClassifier.classify(path: "/etc/hosts", projectRoots: roots)
        XCTAssertNil(node)
    }

    func testFrameworkDetectedAsNextJS() throws {
        let path = tempDir.appendingPathComponent("package.json").path
        let node = RoleClassifier.classify(path: path, projectRoots: roots)
        XCTAssertEqual(node?.framework, .nextjs)
    }
}
