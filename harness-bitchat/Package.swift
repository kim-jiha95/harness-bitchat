// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "BitchatHarness",
    platforms: [
        .macOS(.v13),
    ],
    products: [
        .executable(name: "bitchat-harness", targets: ["BitchatHarness"]),
        .library(name: "BitchatHarnessCore", targets: ["BitchatHarnessCore"]),
    ],
    targets: [
        .target(
            name: "BitchatHarnessCore",
            dependencies: [],
            path: "Sources/BitchatHarnessCore"
        ),
        .executableTarget(
            name: "BitchatHarness",
            dependencies: ["BitchatHarnessCore"],
            path: "Sources/BitchatHarness"
        ),
        .testTarget(
            name: "BitchatHarnessCoreTests",
            dependencies: ["BitchatHarnessCore"],
            path: "Tests/BitchatHarnessCoreTests"
        ),
    ]
)
