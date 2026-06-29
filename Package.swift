// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "TidyDesk",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "TidyDeskCore",
            targets: ["TidyDeskCore"]
        ),
        .executable(
            name: "TidyDesk",
            targets: ["TidyDesk"]
        )
    ],
    targets: [
        .target(
            name: "TidyDeskCore"
        ),
        .executableTarget(
            name: "TidyDesk",
            dependencies: ["TidyDeskCore"]
        ),
        .testTarget(
            name: "TidyDeskCoreTests",
            dependencies: ["TidyDeskCore"]
        )
    ]
)
