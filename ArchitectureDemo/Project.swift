import ProjectDescription

let project = Project(
    name: "ArchitectureDemo",
    organizationName: "Promova",
    packages: [
        .local(path: "Packages/Core"),
        .local(path: "Packages/Networking"),
        .local(path: "Packages/UserFeature"),
    ],
    settings: .settings(
        base: [
            "SWIFT_VERSION": "6.0",
            "IPHONEOS_DEPLOYMENT_TARGET": "17.0",
        ]
    ),
    targets: [
        .target(
            name: "ArchitectureDemo",
            destinations: .iOS,
            product: .app,
            bundleId: "com.promova.architecturedemo",
            deploymentTargets: .iOS("17.0"),
            infoPlist: .extendingDefault(with: [
                "UILaunchScreen": ["UIColorName": ""],
            ]),
            sources: ["App/Sources/**"],
            resources: ["App/Resources/**"],
            dependencies: [
                .package(product: "Core"),
                .package(product: "Networking"),
                .package(product: "UserFeature"),
            ]
        ),
        .target(
            name: "ArchitectureDemoTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "com.promova.architecturedemo.tests",
            sources: ["App/Tests/**"],
            dependencies: [
                .target(name: "ArchitectureDemo"),
            ]
        )
    ]
)
