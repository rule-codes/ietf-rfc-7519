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
            name: "Byte",
            description: "IETF RFC 7519 Standard Library Integration, the glue to byte"
        )
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/binary",
            branch: "main",
            traits: ["Serializer"]
        ),
        .package(
            url: "https://github.com/rule-codes/byte",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/ietf-rfc-7515", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8259", branch: "main"),
        .package(url: "https://github.com/rule-codes/time", branch: "main"),
        .package(url: "https://github.com/rule-codes/ascii", branch: "main", traits: ["Parser", "Serializer"]),
    ],
    targets: [
        .target(
            name: "IETF RFC 7519",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "Binary", package: "binary"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 7515", package: "ietf-rfc-7515"),
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259"),
                .product(name: "Time", package: "time"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "ASCII Grammar", package: "ascii"),
            ]
        ),
        .target(
            name: "IETF RFC 7519 Standard Library Integration",
            dependencies: [
                .target(name: "IETF RFC 7519"),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Byte"])),
            ]
        ),
        .testTarget(
            name: "IETF RFC 7519 Tests",
            dependencies: [
                .target(name: "IETF RFC 7519"),
                .product(name: "Binary", package: "binary"),
                .product(name: "IETF RFC 7515", package: "ietf-rfc-7515"),
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259"),
                .product(name: "Time", package: "time"),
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
