import Foundation

// MARK: - Readiness (harness-design phases that have file-based prerequisites)

/// Snapshot of whether artifact prerequisites exist for a sprint (LLM steps are out-of-process).
public struct HarnessReadinessSnapshot: Sendable, Equatable {
    public var productSpecExists: Bool
    public var sprintContractExists: Bool
    public var sprintContractHasDefinitionOfDone: Bool
    public var bitchatPackageManifestExists: Bool

    public init(
        productSpecExists: Bool,
        sprintContractExists: Bool,
        sprintContractHasDefinitionOfDone: Bool,
        bitchatPackageManifestExists: Bool
    ) {
        self.productSpecExists = productSpecExists
        self.sprintContractExists = sprintContractExists
        self.sprintContractHasDefinitionOfDone = sprintContractHasDefinitionOfDone
        self.bitchatPackageManifestExists = bitchatPackageManifestExists
    }
}

// MARK: - Evaluator cycle (automated gate + QA artifact)

public struct HarnessEvaluatorCycleOptions: Sendable, Equatable {
    /// If true, missing `product-spec.md` is an error (Planner must have run).
    public var requireProductSpec: Bool
    /// If true, missing `sprint-NN-contract.md` is an error.
    public var requireSprintContract: Bool
    /// Write `qa-report-NN.md` after verification.
    public var writeQAReport: Bool
    public var extraTestArguments: [String]

    public init(
        requireProductSpec: Bool = false,
        requireSprintContract: Bool = true,
        writeQAReport: Bool = true,
        extraTestArguments: [String] = []
    ) {
        self.requireProductSpec = requireProductSpec
        self.requireSprintContract = requireSprintContract
        self.writeQAReport = writeQAReport
        self.extraTestArguments = extraTestArguments
    }
}

public struct HarnessEvaluatorCycleResult: Sendable, Equatable {
    public let verification: VerificationReport
    public let qaReportURL: URL?
    public let warnings: [String]
}

public enum HarnessWorkflowError: Error, Sendable, Equatable {
    case missingProductSpec(URL)
    case missingSprintContract(sprintIndex: Int, expectedURL: URL)
    case missingBitchatPackage(URL)
}

/// End-to-end **Swift-driven** portion of [harness design](https://www.anthropic.com/engineering/harness-design-long-running-apps):
/// readiness checks → `swift build` / `swift test` on `bitchat/` → optional QA markdown.
///
/// Planner and Generator remain LLM/IDE-driven; this engine runs the **Evaluator spine** and validates file handoffs.
public struct HarnessWorkflowEngine: Sendable {
    private let pipeline: HarnessEvaluationPipeline

    public init(pipeline: HarnessEvaluationPipeline = HarnessEvaluationPipeline()) {
        self.pipeline = pipeline
    }

    public func readiness(layout: HarnessWorkspaceLayout, sprintIndex: Int) throws -> HarnessReadinessSnapshot {
        let fm = FileManager.default
        let product = fm.fileExists(atPath: layout.productSpecURL.path)
        let contractURL = layout.sprintContractURL(sprintIndex: sprintIndex)
        let contractExists = fm.fileExists(atPath: contractURL.path)
        var dod = false
        if contractExists, let doc = try SprintContractInspector.loadIfPresent(at: contractURL) {
            dod = doc.hasDefinitionOfDoneSection
        }
        let manifest = layout.bitchatPackageRoot.appendingPathComponent("Package.swift", isDirectory: false)
        let pkg = fm.fileExists(atPath: manifest.path)
        return HarnessReadinessSnapshot(
            productSpecExists: product,
            sprintContractExists: contractExists,
            sprintContractHasDefinitionOfDone: dod,
            bitchatPackageManifestExists: pkg
        )
    }

    /// Runs the automated Evaluator loop: verify Bitchat package and optionally emit QA report.
    public func runEvaluatorCycle(
        layout: HarnessWorkspaceLayout,
        sprintIndex: Int,
        options: HarnessEvaluatorCycleOptions = HarnessEvaluatorCycleOptions()
    ) throws -> HarnessEvaluatorCycleResult {
        let snap = try readiness(layout: layout, sprintIndex: sprintIndex)
        var warnings: [String] = []

        if !snap.bitchatPackageManifestExists {
            throw HarnessWorkflowError.missingBitchatPackage(layout.bitchatPackageRoot)
        }

        if options.requireProductSpec && !snap.productSpecExists {
            throw HarnessWorkflowError.missingProductSpec(layout.productSpecURL)
        }
        if !snap.productSpecExists {
            warnings.append(
                "product-spec.md missing under artifacts/ — run Planner (LLM) or write manually before formal sign-off."
            )
        }

        if options.requireSprintContract && !snap.sprintContractExists {
            throw HarnessWorkflowError.missingSprintContract(
                sprintIndex: sprintIndex,
                expectedURL: layout.sprintContractURL(sprintIndex: sprintIndex)
            )
        }
        if snap.sprintContractExists && !snap.sprintContractHasDefinitionOfDone {
            warnings.append(
                "Sprint contract has no obvious “Definition of done” section; confirm contract quality before PASS."
            )
        }

        let report = try pipeline.runFullProjectVerification(
            layout: layout,
            extraTestArguments: options.extraTestArguments
        )

        var qaURL: URL?
        if options.writeQAReport {
            try pipeline.writeQASkeleton(layout: layout, sprintIndex: sprintIndex, report: report)
            qaURL = layout.qaReportURL(sprintIndex: sprintIndex)
        }

        return HarnessEvaluatorCycleResult(verification: report, qaReportURL: qaURL, warnings: warnings)
    }
}
