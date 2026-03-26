import Foundation

/// Long-running harness roles ([Anthropic harness design](https://www.anthropic.com/engineering/harness-design-long-running-apps)).
public enum HarnessAgentRole: String, Sendable, CaseIterable, Codable {
    /// Expands a short prompt into `product-spec.md`.
    case planner
    /// Implements changes under the Bitchat package from sprint contracts.
    case generator
    /// Runs verification (swift build/test) and writes QA artifacts; skeptical of generator self-review.
    case evaluator
}

/// Phases of one sprint loop (contract → implement → verify).
public enum HarnessSprintPhase: String, Sendable, CaseIterable, Codable {
    case contractNegotiation
    case implementation
    case evaluation
    case handoff
}
