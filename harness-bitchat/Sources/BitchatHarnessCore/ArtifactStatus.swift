import Foundation

public struct HarnessArtifactStatus: Sendable, Equatable {
    public var productSpecExists: Bool
    public var currentStateExists: Bool
    public var sprintContractCount: Int
    public var qaReportCount: Int

    public init(
        productSpecExists: Bool,
        currentStateExists: Bool,
        sprintContractCount: Int,
        qaReportCount: Int
    ) {
        self.productSpecExists = productSpecExists
        self.currentStateExists = currentStateExists
        self.sprintContractCount = sprintContractCount
        self.qaReportCount = qaReportCount
    }
}

public enum HarnessArtifactInspector: Sendable {
    public static func status(layout: HarnessWorkspaceLayout) -> HarnessArtifactStatus {
        let fm = FileManager.default
        let product = fm.fileExists(atPath: layout.productSpecURL.path)
        let handoff = fm.fileExists(atPath: layout.currentStateURL.path)

        var contracts = 0
        var qa = 0
        if let items = try? fm.contentsOfDirectory(
            at: layout.artifactsDirectory,
            includingPropertiesForKeys: nil
        ) {
            for u in items {
                let name = u.lastPathComponent
                if name.hasPrefix("sprint-"), name.hasSuffix("-contract.md") {
                    contracts += 1
                }
                if name.hasPrefix("qa-report-"), name.hasSuffix(".md") {
                    qa += 1
                }
            }
        }

        return HarnessArtifactStatus(
            productSpecExists: product,
            currentStateExists: handoff,
            sprintContractCount: contracts,
            qaReportCount: qa
        )
    }
}
