// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-7519",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "IETF RFC 7519", targets: ["IETF RFC 7519"]),
        .library(
            name: "IETF RFC 7519 Standard Library Integration",
            targets: ["IETF RFC 7519 Standard Library Integration"]
        ),
    ],
    traits: [
        .trait(
            name: "RFC7519StandardLibraryIntegration",
            description: "IETF RFC 7519 Standard Library Integration and the dependencies only it needs"
        )
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/standard-library-extensions",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/binary",
            branch: "main",
            traits: ["Serializer"]
        ),
        .package(
            url: "https://github.com/rule-codes/byte",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4648", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/parser",
            branch: "main",
            traits: ["Append", "IteratorLeaves", "Map", "Product", "Skip", "Either", "Iterator", "Collection"]
        ),
        .package(url: "https://github.com/rule-codes/ascii", branch: "main", traits: ["Parser", "Serializer"]),
    ],
    targets: [
        .target(
            name: "IETF RFC 7519",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "Standard Library Extensions", package: "standard-library-extensions"),
                .product(name: "Binary", package: "binary"),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648"),
                .product(name: "Parser", package: "parser"),
                .product(name: "ASCII", package: "ascii"),
            ]
        ),
        .target(
            name: "IETF RFC 7519 Standard Library Integration",
            dependencies: [
                .target(name: "IETF RFC 7519"),
                .product(
                    name: "Byte",
                    package: "byte",
                    condition: .when(traits: ["RFC7519StandardLibraryIntegration"])
                ),
            ]
        ),
        .testTarget(
            name: "IETF RFC 7519 Tests",
            dependencies: [
                .product(name: "Parser", package: "parser"),
                .target(name: "IETF RFC 7519"),
                .product(name: "Binary", package: "binary"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 7519 Standard Library Integration Tests",
            dependencies: [
                .target(name: "IETF RFC 7519"),
                .target(name: "IETF RFC 7519 Standard Library Integration"),
            ]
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
