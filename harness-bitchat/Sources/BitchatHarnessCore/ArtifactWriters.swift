import Foundation

/// Writes `artifacts/product-spec.md` (Planner output seam).
public struct FilePlannerArtifactWriter: PlannerArtifactWriter, Sendable {
    public init() {}

    public func writeProductSpec(markdown: String, to layout: HarnessWorkspaceLayout) throws {
        try FileManager.default.createDirectory(
            at: layout.artifactsDirectory,
            withIntermediateDirectories: true
        )
        try markdown.write(to: layout.productSpecURL, atomically: true, encoding: .utf8)
    }
}

/// Appends a Generator completion note under `artifacts/` (optional traceability).
public struct FileGeneratorCompletionLogger: GeneratorRunner, Sendable {
    public init() {}

    public func noteImplementationComplete(
        sprintIndex: Int,
        summary: String,
        layout: HarnessWorkspaceLayout
    ) throws {
        try FileManager.default.createDirectory(
            at: layout.artifactsDirectory,
            withIntermediateDirectories: true
        )
        let name = String(format: "generator-completion-sprint-%02d.md", sprintIndex)
        let url = layout.artifactsDirectory.appendingPathComponent(name, isDirectory: false)
        let stamp = ISO8601DateFormatter().string(from: Date())
        let body = """
        # Generator completion — Sprint \(sprintIndex)

        **Recorded at:** \(stamp)

        \(summary)
        """
        try body.write(to: url, atomically: true, encoding: .utf8)
    }
}
