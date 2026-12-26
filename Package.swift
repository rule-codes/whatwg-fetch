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
        .package(url: "https://github.com/rule-codes/ascii", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4648", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6454", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8259", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main"),
        .package(url: "https://github.com/rule-codes/whatwg-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/whatwg-infra", branch: "main"),
        .package(url: "https://github.com/rule-codes/whatwg-mimesniff", branch: "main"),
        .package(url: "https://github.com/rule-codes/whatwg-url", branch: "main"),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
    ],
    targets: [
        .target(
            name: "WHATWG Fetch",
            dependencies: [
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648"),
                .product(name: "IETF RFC 6454", package: "ietf-rfc-6454"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "WHATWG", package: "whatwg-publications"),
                .product(name: "WHATWG Infra", package: "whatwg-infra"),
                .product(name: "WHATWG Mimesniff", package: "whatwg-mimesniff"),
                .product(name: "WHATWG URL", package: "whatwg-url"),
                .product(name: "Product Macro", package: "product"),
            ]
        ),
        .testTarget(
            name: "WHATWG Fetch Tests",
            dependencies: [
                .target(name: "WHATWG Fetch"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 6454", package: "ietf-rfc-6454"),
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "WHATWG Mimesniff", package: "whatwg-mimesniff"),
                .product(name: "WHATWG URL", package: "whatwg-url"),
            ],
            exclude: ["Fixtures"]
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
