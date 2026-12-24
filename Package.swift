// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ConnectionLab",
    platforms: [.macOS(.v13), .iOS(.v16)],
    products: [
        .library(name: "ConnectionLab", targets: ["ConnectionLab"]),
        .executable(name: "race", targets: ["Demo"])
    ],
    targets: [
        .target(name: "ConnectionLab"),
        .executableTarget(name: "Demo", dependencies: ["ConnectionLab"]),
        .testTarget(name: "ConnectionLabTests", dependencies: ["ConnectionLab"])
    ]
)
