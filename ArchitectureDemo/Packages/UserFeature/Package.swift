// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "UserFeature",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "UserFeature", targets: ["UserFeature"]),
    ],
    dependencies: [
        .package(path: "../Core"),
        .package(path: "../Networking"),
    ],
    targets: [
        .target(
            name: "UserFeature",
            dependencies: ["Core", "Networking"],
            path: "Sources/UserFeature"
        ),
        .testTarget(
            name: "UserFeatureTests",
            dependencies: ["UserFeature"],
            path: "Tests/UserFeatureTests"
        ),
    ]
)
