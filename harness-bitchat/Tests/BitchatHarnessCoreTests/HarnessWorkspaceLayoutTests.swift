import BitchatHarnessCore
import XCTest

final class HarnessWorkspaceLayoutTests: XCTestCase {
    func testInitDerivesBitchatSibling() {
        let harness = URL(fileURLWithPath: "/tmp/ws/harness-bitchat", isDirectory: true)
        let layout = HarnessWorkspaceLayout(harnessRoot: harness)
        XCTAssertEqual(layout.workspaceRoot.path, "/tmp/ws")
        XCTAssertEqual(layout.bitchatPackageRoot.path, "/tmp/ws/bitchat")
    }

    func testResolveHarnessRootFindsMarker() throws {
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: tmp.appendingPathComponent("agents"), withIntermediateDirectories: true)
        let marker = tmp.appendingPathComponent("agents/planner.system.md")
        try "x".write(to: marker, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: tmp) }

        let nested = tmp.appendingPathComponent("deep/nested", isDirectory: true)
        try FileManager.default.createDirectory(at: nested, withIntermediateDirectories: true)
        XCTAssertEqual(HarnessWorkspaceLayout.resolveHarnessRoot(start: nested)?.path, tmp.path)
    }
}
