import Foundation

/// Maps harness-design concepts to the pieces that are implemented **in Swift** vs **out-of-process** (LLM/IDE).
///
/// - **Planner:** produce `artifacts/product-spec.md` — use `FilePlannerArtifactWriter` after LLM output, or write by hand.
/// - **Contract:** produce `artifacts/sprint-NN-contract.md` — human/LLM; validate presence with `HarnessWorkflowEngine.readiness`.
/// - **Generator:** edit `bitchat/` — IDE/agent; optionally log with `FileGeneratorCompletionLogger`.
/// - **Evaluator:** `HarnessWorkflowEngine.runEvaluatorCycle` → `swift build` / `swift test` + `qa-report-NN.md`.
/// - **Handoff:** `HandoffInitializer` → `current-state.md`.
public enum HarnessDesignSwiftBridge: Sendable {
    public static func plannerWriter() -> PlannerArtifactWriter { FilePlannerArtifactWriter() }
    public static func generatorLogger() -> GeneratorRunner { FileGeneratorCompletionLogger() }
    public static func workflowEngine() -> HarnessWorkflowEngine { HarnessWorkflowEngine() }
    public static func evaluationPipeline() -> HarnessEvaluationPipeline { HarnessEvaluationPipeline() }
}
