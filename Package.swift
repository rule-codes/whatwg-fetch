// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "whatwg-fetch",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "WHATWG Fetch", targets: ["WHATWG Fetch"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/whatwg", branch: "main")
    ],
    targets: [
        .target(
            name: "WHATWG Fetch",
            dependencies: [
                .product(name: "WHATWG", package: "whatwg")
            ]
        ),
        .testTarget(
            name: "WHATWG Fetch Tests",
            dependencies: [.target(name: "WHATWG Fetch")]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
