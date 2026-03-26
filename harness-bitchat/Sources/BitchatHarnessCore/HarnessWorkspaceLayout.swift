import Foundation

/// Filesystem layout: `harness-bitchat/` folder next to `bitchat/` at workspace root.
public struct HarnessWorkspaceLayout: Sendable, Equatable {
    /// Directory that contains `Package.swift` of this harness, `agents/`, `artifacts/`, etc.
    public var harnessRoot: URL
    /// Parent of `harnessRoot`; expected to contain `bitchat/`.
    public var workspaceRoot: URL
    /// Bitchat Swift package root (`Package.swift` for the app).
    public var bitchatPackageRoot: URL

    public init(harnessRoot: URL) {
        let h = harnessRoot.standardizedFileURL
        self.harnessRoot = h
        self.workspaceRoot = h.deletingLastPathComponent()
        self.bitchatPackageRoot = workspaceRoot.appendingPathComponent("bitchat", isDirectory: true)
    }

    /// Walk up from `start` to find a directory containing `agents/planner.system.md`.
    public static func resolveHarnessRoot(start: URL) -> URL? {
        var u = start.standardizedFileURL
        for _ in 0 ..< 8 {
            let marker = u.appendingPathComponent("agents/planner.system.md", isDirectory: false)
            if FileManager.default.fileExists(atPath: marker.path) {
                return u
            }
            let parent = u.deletingLastPathComponent()
            if parent.path == u.path { break }
            u = parent
        }
        return nil
    }

    public var agentsDirectory: URL {
        harnessRoot.appendingPathComponent("agents", isDirectory: true)
    }

    public var promptsDirectory: URL {
        harnessRoot.appendingPathComponent("prompts", isDirectory: true)
    }

    public var artifactsDirectory: URL {
        harnessRoot.appendingPathComponent("artifacts", isDirectory: true)
    }

    public var policiesDirectory: URL {
        harnessRoot.appendingPathComponent("policies", isDirectory: true)
    }

    public var productSpecURL: URL {
        artifactsDirectory.appendingPathComponent("product-spec.md", isDirectory: false)
    }

    public var handoffTemplateURL: URL {
        promptsDirectory.appendingPathComponent("handoff.template.md", isDirectory: false)
    }

    public var currentStateURL: URL {
        artifactsDirectory.appendingPathComponent("current-state.md", isDirectory: false)
    }

    public func sprintContractURL(sprintIndex: Int) -> URL {
        artifactsDirectory.appendingPathComponent(
            String(format: "sprint-%02d-contract.md", sprintIndex),
            isDirectory: false
        )
    }

    public func qaReportURL(sprintIndex: Int) -> URL {
        artifactsDirectory.appendingPathComponent(
            String(format: "qa-report-%02d.md", sprintIndex),
            isDirectory: false
        )
    }
}
