import Foundation

/// Lightweight inspection of `sprint-NN-contract.md` (no full markdown parser).
public struct SprintContractDocument: Sendable, Equatable {
    public let raw: String

    public init(raw: String) {
        self.raw = raw
    }

    /// Heuristic: contract templates use a “Definition of done” section.
    public var hasDefinitionOfDoneSection: Bool {
        raw.range(of: "definition of done", options: [.caseInsensitive, .diacriticInsensitive]) != nil
    }
}

public enum SprintContractInspector: Sendable {
    public static func loadIfPresent(at url: URL) throws -> SprintContractDocument? {
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        let raw = try String(contentsOf: url, encoding: .utf8)
        return SprintContractDocument(raw: raw)
    }
}
