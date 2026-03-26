import Foundation

/// File-backed handoff between sessions (context reset). Implementations may be LLM-driven.
public protocol PlannerArtifactWriter: Sendable {
    func writeProductSpec(markdown: String, to layout: HarnessWorkspaceLayout) throws
}

/// Drives edits in `bitchat/`; typically external (IDE agent). No default in this package.
public protocol GeneratorRunner: Sendable {
    /// Human or agent implements; this protocol is a seam for future automation.
    func noteImplementationComplete(sprintIndex: Int, summary: String, layout: HarnessWorkspaceLayout) throws
}

/// Automated gate + optional markdown report; `HarnessEvaluationPipeline` implements the Swift part.
public protocol EvaluatorAutomatedGate: Sendable {
    func verifyBitchatPackage(layout: HarnessWorkspaceLayout) throws -> VerificationReport
}

extension HarnessEvaluationPipeline: EvaluatorAutomatedGate {
    public func verifyBitchatPackage(layout: HarnessWorkspaceLayout) throws -> VerificationReport {
        try runFullProjectVerification(layout: layout)
    }
}
