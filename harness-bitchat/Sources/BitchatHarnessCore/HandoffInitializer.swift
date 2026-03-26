import Foundation

public enum HandoffInitializerError: Error, Sendable {
    case templateMissing(URL)
    case targetAlreadyExists(URL)
}

public struct HandoffInitializer: Sendable {
    public init() {}

    /// Copies `prompts/handoff.template.md` → `artifacts/current-state.md` if absent.
    public func createHandoffFromTemplate(layout: HarnessWorkspaceLayout) throws {
        let fm = FileManager.default
        let src = layout.handoffTemplateURL
        let dst = layout.currentStateURL
        guard fm.fileExists(atPath: src.path) else {
            throw HandoffInitializerError.templateMissing(src)
        }
        if fm.fileExists(atPath: dst.path) {
            throw HandoffInitializerError.targetAlreadyExists(dst)
        }
        try fm.createDirectory(at: layout.artifactsDirectory, withIntermediateDirectories: true)
        try fm.copyItem(at: src, to: dst)
    }
}
