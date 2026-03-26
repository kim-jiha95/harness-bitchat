import Foundation

public struct VerificationReport: Sendable, Equatable {
    public var buildExitCode: Int32
    public var buildOutput: String
    public var testExitCode: Int32
    public var testOutput: String

    public var buildSucceeded: Bool { buildExitCode == 0 }
    public var testSucceeded: Bool { testExitCode == 0 }
    public var isFullySuccessful: Bool { buildSucceeded && testSucceeded }

    public init(buildExitCode: Int32, buildOutput: String, testExitCode: Int32, testOutput: String) {
        self.buildExitCode = buildExitCode
        self.buildOutput = buildOutput
        self.testExitCode = testExitCode
        self.testOutput = testOutput
    }
}

public enum SwiftPackageVerifierError: Error, Sendable, Equatable {
    case packageSwiftMissing(URL)
    case processLaunchFailed(String)
}

/// Runs `swift build` and `swift test` in a package directory (Evaluator’s automated gate).
public struct SwiftPackageVerifier: Sendable {
    public init() {}

    public func verifyBuildAndTest(
        packageDirectory: URL,
        parallelTests: Bool = true,
        extraTestArguments: [String] = []
    ) throws -> VerificationReport {
        let dir = packageDirectory.standardizedFileURL
        let manifest = dir.appendingPathComponent("Package.swift", isDirectory: false)
        guard FileManager.default.fileExists(atPath: manifest.path) else {
            throw SwiftPackageVerifierError.packageSwiftMissing(dir)
        }

        let buildOut = try runEnvSwift(arguments: ["build"], cwd: dir)
        let testArgs = ["test"] + (parallelTests ? ["--parallel"] : []) + extraTestArguments
        let testOut = try runEnvSwift(arguments: testArgs, cwd: dir)

        return VerificationReport(
            buildExitCode: buildOut.status,
            buildOutput: buildOut.output,
            testExitCode: testOut.status,
            testOutput: testOut.output
        )
    }

    private func runEnvSwift(arguments: [String], cwd: URL) throws -> (status: Int32, output: String) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        p.arguments = ["swift"] + arguments
        p.currentDirectoryURL = cwd

        let pipe = Pipe()
        p.standardOutput = pipe
        p.standardError = pipe

        do {
            try p.run()
        } catch {
            throw SwiftPackageVerifierError.processLaunchFailed(error.localizedDescription)
        }
        p.waitUntilExit()

        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        let text = String(data: data, encoding: .utf8) ?? ""

        return (p.terminationStatus, text)
    }
}
