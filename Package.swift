// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "Penfold",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "Penfold", targets: ["PenfoldApp"])
    ],
    targets: [
        .executableTarget(
            name: "PenfoldApp",
            path: "Sources/PenfoldApp"
        ),
        .testTarget(
            name: "PenfoldAppTests",
            dependencies: ["PenfoldApp"],
            path: "Tests/PenfoldAppTests"
        )
    ]
)
