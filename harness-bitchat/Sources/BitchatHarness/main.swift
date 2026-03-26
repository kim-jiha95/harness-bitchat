import BitchatHarnessCore
import Foundation

@main
struct CLI {
    static func main() {
        do {
            try run()
        } catch {
            fputs("\(error)\n", stderr)
            exit(1)
        }
    }

    private static func run() throws {
        var args = Array(CommandLine.arguments.dropFirst())
        guard let cmd = args.first else {
            printUsage()
            exit(2)
        }
        args.removeFirst()

        let harnessRoot = resolveRoot(args: &args)

        switch cmd {
        case "help", "-h", "--help":
            printUsage()
        case "paths":
            try printPaths(root: harnessRoot)
        case "verify":
            try runVerify(root: harnessRoot, args: args)
        case "check-readiness":
            try runCheckReadiness(root: harnessRoot, args: args)
        case "run":
            try runHarnessCycle(root: harnessRoot, args: args)
        case "artifacts-status":
            try printArtifacts(root: harnessRoot)
        case "init-handoff":
            try runInitHandoff(root: harnessRoot)
        case "eval-write-report":
            try runEvalWriteReport(root: harnessRoot, args: args)
        default:
            fputs("unknown command: \(cmd)\n", stderr)
            printUsage()
            exit(2)
        }
    }

    private static func resolveRoot(args: inout [String]) -> URL {
        if let i = args.firstIndex(of: "--harness-root"), i + 1 < args.count {
            let path = args[i + 1]
            args.remove(at: i + 1)
            args.remove(at: i)
            return URL(fileURLWithPath: path, isDirectory: true).standardizedFileURL
        }
        if let env = ProcessInfo.processInfo.environment["HARNESS_BITCHAT_ROOT"],
           !env.isEmpty {
            return URL(fileURLWithPath: env, isDirectory: true).standardizedFileURL
        }
        let cwd = URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)
        if let r = HarnessWorkspaceLayout.resolveHarnessRoot(start: cwd) {
            return r
        }
        return cwd
    }

    private static func printUsage() {
        print(
            """
            bitchat-harness — Bitchat long-running harness (Swift gate + artifacts)

            Usage:
              bitchat-harness paths [--harness-root <dir>]
              bitchat-harness check-readiness [--harness-root <dir>] [--sprint N]
              bitchat-harness run [--harness-root <dir>] [--sprint N] [--strict] [--no-qa] [-- <swift test args...>]
              bitchat-harness verify [--harness-root <dir>] [-- <swift test args...>]
              bitchat-harness artifacts-status [--harness-root <dir>]
              bitchat-harness init-handoff [--harness-root <dir>]
              bitchat-harness eval-write-report [--harness-root <dir>] [--sprint N]

            Environment:
              HARNESS_BITCHAT_ROOT   Path to this harness folder (optional if cwd is inside harness)

            Design:
              Planner / Generator are LLM-driven (see agents/). Swift code runs readiness checks
              and the Evaluator automated gate (swift build + swift test on ../bitchat).
            """
        )
    }

    private static func printPaths(root: URL) throws {
        let layout = HarnessWorkspaceLayout(harnessRoot: root)
        print("harnessRoot:          \(layout.harnessRoot.path)")
        print("workspaceRoot:        \(layout.workspaceRoot.path)")
        print("bitchatPackageRoot:   \(layout.bitchatPackageRoot.path)")
        print("product-spec:         \(layout.productSpecURL.path)")
        if !FileManager.default.fileExists(atPath: layout.bitchatPackageRoot.appendingPathComponent("Package.swift").path) {
            fputs("warning: bitchat Package.swift not found at expected path.\n", stderr)
        }
    }

    private static func runVerify(root: URL, args: [String]) throws {
        let layout = HarnessWorkspaceLayout(harnessRoot: root)
        var extra: [String] = []
        if let sep = args.firstIndex(of: "--") {
            extra = Array(args.suffix(from: args.index(after: sep)))
        }
        let pipeline = HarnessEvaluationPipeline()
        let report = try pipeline.runFullProjectVerification(layout: layout, extraTestArguments: extra)
        if !report.buildOutput.isEmpty {
            print("--- swift build ---")
            print(report.buildOutput)
        }
        if !report.testOutput.isEmpty {
            print("--- swift test ---")
            print(report.testOutput)
        }
        print("build exit: \(report.buildExitCode)  test exit: \(report.testExitCode)")
        if !report.isFullySuccessful {
            exit(1)
        }
    }

    private static func printArtifacts(root: URL) throws {
        let layout = HarnessWorkspaceLayout(harnessRoot: root)
        let s = HarnessArtifactInspector.status(layout: layout)
        print("product-spec.md:     \(s.productSpecExists)")
        print("current-state.md:    \(s.currentStateExists)")
        print("sprint contracts:    \(s.sprintContractCount)")
        print("qa reports:          \(s.qaReportCount)")
    }

    private static func runInitHandoff(root: URL) throws {
        let layout = HarnessWorkspaceLayout(harnessRoot: root)
        do {
            try HandoffInitializer().createHandoffFromTemplate(layout: layout)
            print("created \(layout.currentStateURL.path)")
        } catch HandoffInitializerError.targetAlreadyExists(let u) {
            fputs("exists (skipped): \(u.path)\n", stderr)
        }
    }

    private static func parseSprintAndSwiftArgs(_ args: [String]) -> (sprint: Int, rest: [String], swiftExtra: [String]) {
        var sprint = 1
        var rest = args
        var swiftExtra: [String] = []
        if let sep = rest.firstIndex(of: "--") {
            swiftExtra = Array(rest[rest.index(after: sep)...])
            rest = Array(rest[..<sep])
        }
        var i = 0
        while i < rest.count {
            if rest[i] == "--sprint", i + 1 < rest.count, let n = Int(rest[i + 1]) {
                sprint = n
                rest.remove(at: i + 1)
                rest.remove(at: i)
            } else {
                i += 1
            }
        }
        return (sprint, rest, swiftExtra)
    }

    private static func runCheckReadiness(root: URL, args: [String]) throws {
        let (sprint, _, _) = parseSprintAndSwiftArgs(args)
        let layout = HarnessWorkspaceLayout(harnessRoot: root)
        let engine = HarnessWorkflowEngine()
        let snap = try engine.readiness(layout: layout, sprintIndex: sprint)
        print("Sprint: \(sprint)")
        print("product-spec.md:              \(snap.productSpecExists)")
        print("sprint contract:              \(snap.sprintContractExists)")
        print("contract has Definition done: \(snap.sprintContractHasDefinitionOfDone)")
        print("bitchat Package.swift:        \(snap.bitchatPackageManifestExists)")
    }

    private static func runHarnessCycle(root: URL, args: [String]) throws {
        let (sprint, flags, swiftExtra) = parseSprintAndSwiftArgs(args)
        let strict = flags.contains("--strict")
        let noQA = flags.contains("--no-qa")

        let layout = HarnessWorkspaceLayout(harnessRoot: root)
        let engine = HarnessWorkflowEngine()
        let options = HarnessEvaluatorCycleOptions(
            requireProductSpec: strict,
            requireSprintContract: true,
            writeQAReport: !noQA,
            extraTestArguments: swiftExtra
        )
        let result = try engine.runEvaluatorCycle(layout: layout, sprintIndex: sprint, options: options)
        for w in result.warnings {
            fputs("warning: \(w)\n", stderr)
        }
        if let qa = result.qaReportURL {
            print("qa report: \(qa.path)")
        }
        print("build exit: \(result.verification.buildExitCode)  test exit: \(result.verification.testExitCode)")
        if !result.verification.buildOutput.isEmpty {
            print("--- swift build ---")
            print(result.verification.buildOutput)
        }
        if !result.verification.testOutput.isEmpty {
            print("--- swift test ---")
            print(result.verification.testOutput)
        }
        if !result.verification.isFullySuccessful {
            exit(1)
        }
    }

    private static func runEvalWriteReport(root: URL, args: [String]) throws {
        var sprint = 1
        var i = 0
        while i < args.count {
            if args[i] == "--sprint", i + 1 < args.count, let n = Int(args[i + 1]) {
                sprint = n
                i += 2
            } else {
                i += 1
            }
        }
        let layout = HarnessWorkspaceLayout(harnessRoot: root)
        let pipeline = HarnessEvaluationPipeline()
        let report = try pipeline.runFullProjectVerification(layout: layout)
        try pipeline.writeQASkeleton(layout: layout, sprintIndex: sprint, report: report)
        print("wrote \(layout.qaReportURL(sprintIndex: sprint).path)")
        if !report.isFullySuccessful {
            exit(1)
        }
    }
}
