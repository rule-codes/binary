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
        .library(name: "Binary Parser", targets: ["Binary Parser"]),
    ],
    traits: [
        .trait(name: "Base", description: "Absorbed Base integration"),
        .trait(name: "Byte", description: "Absorbed Byte integration"),
        .trait(name: "LEB128", description: "Absorbed LEB128 integration"),
        .trait(name: "Serializer", description: "Absorbed Serializer integration"),

        .trait(
            name: "Cursor",
            description: "Checked binary positions and explicitly wrapping unchecked movement"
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
        .package(url: "https://github.com/rule-codes/witness", branch: "main"),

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
        .package(url: "https://github.com/rule-codes/checkpoint", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/buffer",
            branch: "main",
            traits: [
                .trait(name: "Linear", condition: .when(traits: ["Parser"])),
                .trait(name: "Sharing", condition: .when(traits: ["Parser"])),
            ]
        ),
    ],
    targets: [
        .target(
            name: "Binary",
            dependencies: [
                .product(name: "Byte", package: "byte"),
                .product(name: "Parser", package: "parser"),
                .product(name: "Property", package: "property"),
                .product(name: "Serializer", package: "serializer"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Witness", package: "witness"),

                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Index", package: "index"),
                .product(name: "Span", package: "span"),
            ],
            path: "Sources/Binary"
        ),
        .target(
            name: "Binary Parser",
            dependencies: [
                .target(name: "Binary"),
                .product(name: "Buffer Linear", package: "buffer"),
                .product(name: "Buffer Sharing", package: "buffer"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Checkpoint", package: "checkpoint"),
                .product(name: "Cursor", package: "cursor"),
                .product(name: "Either", package: "either"),
                .product(name: "Graph", package: "graph"),
                .product(name: "Index", package: "index"),
                .product(name: "Machine", package: "machine"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Parser", package: "parser"),
                .product(name: "Span", package: "span"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Vector", package: "vector"),
            ]
        ),

        .testTarget(
            name: "Binary Tests",
            dependencies: [
                .target(name: "Binary"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Tests/Binary Tests"
        ),
        .testTarget(
            name: "Absorbed swift-binary-base Binary Base Tests",
            dependencies: [
                .target(name: "Binary"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Cardinal", package: "cardinal"),
            ],
            path: "Tests/Absorbed/swift-binary-base/Binary Base Tests"
        ),
        .testTarget(
            name: "Absorbed swift-binary-byte Binary Byte Tests",
            dependencies: [.target(name: "Binary"), .product(name: "Byte", package: "byte")],
            path: "Tests/Absorbed/swift-binary-byte/Binary Byte Tests"
        ),
        .testTarget(
            name: "Absorbed swift-binary-leb128 Binary LEB128 Parser Tests",
            dependencies: [
                .target(name: "Binary"),
                .product(name: "Byte", package: "byte"),
            ],
            path: "Tests/Absorbed/swift-binary-leb128/Binary LEB128 Parser Tests"
        ),
        .testTarget(
            name: "Absorbed swift-binary-leb128 Binary LEB128 Tests",
            dependencies: [
                .target(name: "Binary"),
                .product(name: "Byte", package: "byte"),
            ],
            path: "Tests/Absorbed/swift-binary-leb128/Binary LEB128 Tests"
        ),
        .testTarget(
            name: "Absorbed swift-binary-serializer Binary Serializer Tests",
            dependencies: [
                .target(name: "Binary"),
                .product(name: "Byte", package: "byte"),
            ],
            path: "Tests/Absorbed/swift-binary-serializer/Binary Serializer Tests"
        ),
        .testTarget(
            name: "Decision Binary Cursor Tests",
            dependencies: [
                .target(name: "Binary", condition: .when(traits: ["Cursor"])),
                .product(name: "Byte", package: "byte"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Span", package: "span"),
            ],
            path: "Tests/Decision Binary Cursor/Binary Cursor Tests"
        ),
        .testTarget(
            name: "Binary Parser Tests",
            dependencies: [
                .target(name: "Binary"),
                .target(name: "Binary Parser"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Index", package: "index"),
                .product(name: "Index Test Support", package: "index"),
                .product(name: "Machine", package: "machine"),
                .product(name: "Span", package: "span"),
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
