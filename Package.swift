// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "binary",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Binary", targets: ["Binary"]),
        .library(name: "Binary CPU Integration", targets: ["Binary CPU Integration"]),
        .library(name: "Binary Parser", targets: ["Binary Parser"]),
        .library(
            name: "Binary Standard Library Integration",
            targets: ["Binary Standard Library Integration"]
        ),
        .library(
            name: "Binary Test Support",
            targets: ["Binary Test Support"]
        ),
    ],
    traits: [
        .trait(name: "Base", description: "Absorbed Base integration"),
        .trait(name: "Byte", description: "Absorbed Byte integration"),
        .trait(name: "LEB128", description: "Absorbed LEB128 integration"),
        .trait(name: "Serializer", description: "Absorbed Serializer integration"),

        .trait(
            name: "Cursor",
            description: "Checked binary positions over a span of bytes"
        ),
        .trait(
            name: "Parser",
            description: "Binary Machine, Binary Parse and the parsers built on them",
            enabledTraits: ["LEB128"]
        ),
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/byte",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/parser",
            branch: "main",
            traits: [
                .trait(name: "IteratorLeaves", condition: .when(traits: ["Parser"])),
                .trait(name: "Either", condition: .when(traits: ["Parser"])),
                .trait(name: "Iterator", condition: .when(traits: ["Parser"])),
            ]
        ),
        .package(url: "https://github.com/rule-codes/property", branch: "main"),
        .package(url: "https://github.com/rule-codes/serializer", branch: "main"),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),

        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/difference", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/index", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/span",
            branch: "main",
            traits: [.trait(name: "Iterator", condition: .when(traits: ["Parser"]))]
        ),
        .package(url: "https://github.com/rule-codes/graph", branch: "main"),
        .package(url: "https://github.com/rule-codes/machine", branch: "main"),
        .package(url: "https://github.com/rule-codes/vector", branch: "main"),
        .package(url: "https://github.com/rule-codes/either", branch: "main"),
        .package(url: "https://github.com/rule-codes/cursor", branch: "main"),
        .package(url: "https://github.com/rule-codes/cpu", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/buffer",
            branch: "main",
            traits: [
                .trait(name: "Linear", condition: .when(traits: ["Parser"])),
                .trait(name: "Sharing", condition: .when(traits: ["Parser"])),
            ]
        ),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Binary",
            dependencies: [
                .product(name: "Byte", package: "byte"),
                .product(name: "CPU", package: "cpu", condition: .when(traits: ["Base"])),
                .product(name: "Parser", package: "parser"),
                .product(name: "Property", package: "property", condition: .when(traits: ["Base"])),
                .product(name: "Serializer", package: "serializer", condition: .when(traits: ["Serializer"])),
                .product(name: "Tagged", package: "tagged"),

                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Difference", package: "difference", condition: .when(traits: ["Cursor"])),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Index", package: "index", condition: .when(traits: ["Cursor"])),
                .product(name: "Span", package: "span", condition: .when(traits: ["Cursor"])),
            ],
            path: "Sources/Binary"
        ),
        .target(
            name: "Binary Standard Library Integration",
            dependencies: [
                .target(name: "Binary"),
                .product(name: "Byte", package: "byte"),
            ]
        ),
        .target(
            name: "Binary CPU Integration",
            dependencies: [
                .target(name: "Binary"),
                .product(name: "CPU", package: "cpu", condition: .when(traits: ["Serializer"])),
            ]
        ),
        .target(
            name: "Binary Parser",
            dependencies: [
                .target(name: "Binary"),
                .product(name: "Buffer Linear", package: "buffer", condition: .when(traits: ["Parser"])),
                .product(name: "Buffer Sharing", package: "buffer", condition: .when(traits: ["Parser"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Parser"])),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Parser"])),
                .product(name: "Cursor", package: "cursor", condition: .when(traits: ["Parser"])),
                .product(name: "Either", package: "either", condition: .when(traits: ["Parser"])),
                .product(name: "Graph", package: "graph", condition: .when(traits: ["Parser"])),
                .product(name: "Index", package: "index", condition: .when(traits: ["Parser"])),
                .product(name: "Machine", package: "machine", condition: .when(traits: ["Parser"])),
                .product(name: "Ordinal", package: "ordinal", condition: .when(traits: ["Parser"])),
                .product(name: "Parser", package: "parser", condition: .when(traits: ["Parser"])),
                .product(name: "Span", package: "span", condition: .when(traits: ["Parser"])),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["Parser"])),
                .product(name: "Vector", package: "vector", condition: .when(traits: ["Parser"])),
            ]
        ),

        .target(
            name: "Binary Test Support",
            dependencies: [
                .target(name: "Binary"),
                .target(name: "Binary Parser", condition: .when(traits: ["Parser"])),
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Binary Tests",
            dependencies: [
                .target(name: "Binary Test Support"),
                .target(name: "Binary"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Difference", package: "difference", condition: .when(traits: ["Cursor"])),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Span", package: "span", condition: .when(traits: ["Cursor"])),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "Binary Standard Library Integration Tests",
            dependencies: [
                .target(name: "Binary"),
                .target(name: "Binary Standard Library Integration"),
            ]
        ),
        .testTarget(
            name: "Binary CPU Integration Tests",
            dependencies: [
                .target(name: "Binary"),
                .target(name: "Binary CPU Integration"),
                .product(name: "Byte", package: "byte"),
                .product(name: "CPU", package: "cpu", condition: .when(traits: ["Serializer"])),
            ]
        ),
        .testTarget(
            name: "Binary Parser Tests",
            dependencies: [
                .target(name: "Binary Test Support"),
                .target(name: "Binary"),
                .target(name: "Binary Parser"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Index", package: "index", condition: .when(traits: ["Parser"])),
                .product(name: "Machine", package: "machine", condition: .when(traits: ["Parser"])),
                .product(name: "Span", package: "span", condition: .when(traits: ["Parser"])),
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
