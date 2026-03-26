import BitchatHarnessCore
import XCTest

final class HarnessWorkflowEngineTests: XCTestCase {
    func testReadinessReflectsMissingFiles() throws {
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let harness = tmp.appendingPathComponent("harness", isDirectory: true)
        try FileManager.default.createDirectory(at: harness.appendingPathComponent("artifacts"), withIntermediateDirectories: true)
        let bitchat = tmp.appendingPathComponent("bitchat", isDirectory: true)
        try FileManager.default.createDirectory(at: bitchat, withIntermediateDirectories: true)
        try "// stub".write(
            to: bitchat.appendingPathComponent("Package.swift", isDirectory: false),
            atomically: true,
            encoding: .utf8
        )
        let layout = HarnessWorkspaceLayout(harnessRoot: harness)
        let engine = HarnessWorkflowEngine()
        let snap = try engine.readiness(layout: layout, sprintIndex: 1)
        XCTAssertTrue(snap.bitchatPackageManifestExists)
        XCTAssertFalse(snap.productSpecExists)
        XCTAssertFalse(snap.sprintContractExists)
        XCTAssertFalse(snap.sprintContractHasDefinitionOfDone)
        try? FileManager.default.removeItem(at: tmp)
    }

    func testSprintContractDefinitionOfDoneHeuristic() {
        let ok = SprintContractDocument(raw: "## Definition of done\n\n1. x")
        XCTAssertTrue(ok.hasDefinitionOfDoneSection)
        let bad = SprintContractDocument(raw: "# Sprint\nno dod")
        XCTAssertFalse(bad.hasDefinitionOfDoneSection)
    }
}
