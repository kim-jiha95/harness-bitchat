import Foundation

/// Orchestrates the **evaluation** step of the harness: prove the Bitchat package is green.
/// Planner/Generator LLM calls live outside this library; this is the verifiable gate.
public struct HarnessEvaluationPipeline: Sendable {
    private let verifier: SwiftPackageVerifier

    public init(verifier: SwiftPackageVerifier = SwiftPackageVerifier()) {
        self.verifier = verifier
    }

    public func runFullProjectVerification(
        layout: HarnessWorkspaceLayout,
        extraTestArguments: [String] = []
    ) throws -> VerificationReport {
        try verifier.verifyBuildAndTest(
            packageDirectory: layout.bitchatPackageRoot,
            parallelTests: true,
            extraTestArguments: extraTestArguments
        )
    }

    /// Writes a minimal QA skeleton referencing verification result (Evaluator artifact seed).
    public func writeQASkeleton(
        layout: HarnessWorkspaceLayout,
        sprintIndex: Int,
        report: VerificationReport
    ) throws {
        try FileManager.default.createDirectory(
            at: layout.artifactsDirectory,
            withIntermediateDirectories: true
        )
        let url = layout.qaReportURL(sprintIndex: sprintIndex)
        let verdict = report.isFullySuccessful ? "PASS" : "FAIL"
        let body = """
        # QA report — Sprint \(sprintIndex)

        **Verdict (automated gate):** \(verdict)

        ## Swift build
        - Exit code: \(report.buildExitCode)

        ```
        \(truncate(report.buildOutput, maxChars: 12_000))
        ```

        ## Swift test
        - Exit code: \(report.testExitCode)

        ```
        \(truncate(report.testOutput, maxChars: 12_000))
        ```

        ## Manual / skeptical review
        - (Evaluator: fill after reading contract and code.)

        """
        try body.write(to: url, atomically: true, encoding: .utf8)
    }
}

private func truncate(_ s: String, maxChars: Int) -> String {
    guard s.count > maxChars else { return s }
    let idx = s.index(s.startIndex, offsetBy: maxChars)
    return String(s[..<idx]) + "\n\n… (truncated)\n"
}
