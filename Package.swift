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

        .library(name: "Binary Foundation Integration", targets: ["Binary Foundation Integration"]),
        .library(name: "Binary Test Support", targets: ["Binary Test Support"]),
        .library(name: "Binary Base Test Support", targets: ["Binary Base Test Support"]),
        .library(
            name: "Binary LEB128 Parser Test Support",
            targets: ["Binary LEB128 Parser Test Support"]
        ),
        .library(name: "Binary LEB128 Test Support", targets: ["Binary LEB128 Test Support"]),
        .library(
            name: "Binary Serializer Test Support",
            targets: ["Binary Serializer Test Support"]
        ),

        .library(name: "Binary Cursor Test Support", targets: ["Binary Cursor Test Support"]),
        .library(name: "Binary Machine", targets: ["Binary Machine"]),
        .library(name: "Binary Borrowed", targets: ["Binary Borrowed"]),
        .library(name: "Binary Parse", targets: ["Binary Parse"]),
        .library(name: "Binary Parseable", targets: ["Binary Parseable"]),
        .library(name: "Binary Integer", targets: ["Binary Integer"]),
        .library(name: "Binary Parser", targets: ["Binary Parser"]),
        .library(name: "Binary Parser Test Support", targets: ["Binary Parser Test Support"]),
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
            traits: [.trait(name: "IteratorLeaves", condition: .when(traits: ["Parser"])), .trait(name: "Either", condition: .when(traits: ["Parser"])), .trait(name: "Iterator", condition: .when(traits: ["Parser"]))]
        ),
        .package(url: "https://github.com/rule-codes/property", branch: "main"),
        .package(url: "https://github.com/rule-codes/serializer", branch: "main"),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/witness", branch: "main"),

        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/difference", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/index", branch: "main"),
        .package(url: "https://github.com/rule-codes/span", branch: "main", traits: [.trait(name: "Iterator", condition: .when(traits: ["Parser"]))]),
        .package(url: "https://github.com/rule-codes/graph", branch: "main"),
        .package(url: "https://github.com/rule-codes/machine", branch: "main"),
        .package(url: "https://github.com/rule-codes/vector", branch: "main"),
        .package(url: "https://github.com/rule-codes/either", branch: "main"),
        .package(url: "https://github.com/rule-codes/cursor", branch: "main"),
        .package(url: "https://github.com/rule-codes/checkpoint", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/buffer",
            branch: "main",
            traits: [.trait(name: "Linear", condition: .when(traits: ["Parser"])), .trait(name: "Shared", condition: .when(traits: ["Parser"]))]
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
            name: "Binary Foundation Integration",
            dependencies: [
                .target(name: "Binary")
            ],
            path: "Sources/Binary Foundation Integration"
        ),
        .target(
            name: "Binary Test Support",
            dependencies: [
                .target(name: "Binary")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Binary Tests",
            dependencies: [
                .target(name: "Binary"),
                .target(name: "Binary Test Support"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Tests/Binary Tests"
        ),
        .testTarget(
            name: "Absorbed swift-binary-base Binary Base Tests",
            dependencies: [
                .target(name: "Binary"), .target(name: "Binary Base Test Support"),
                .product(name: "Byte", package: "byte"),
            ],
            path: "Tests/Absorbed/swift-binary-base/Binary Base Tests"
        ),
        .target(
            name: "Binary Base Test Support",
            dependencies: [.target(name: "Binary")],
            path: "Tests/Absorbed/swift-binary-base/Support"
        ),
        .testTarget(
            name: "Absorbed swift-binary-byte Binary Byte Tests",
            dependencies: [.target(name: "Binary"), .product(name: "Byte", package: "byte")],
            path: "Tests/Absorbed/swift-binary-byte/Binary Byte Tests"
        ),
        .testTarget(
            name: "Absorbed swift-binary-leb128 Binary LEB128 Parser Tests",
            dependencies: [
                .target(name: "Binary"), .target(name: "Binary LEB128 Parser Test Support"),
                .product(name: "Byte", package: "byte"),
            ],
            path: "Tests/Absorbed/swift-binary-leb128/Binary LEB128 Parser Tests"
        ),
        .testTarget(
            name: "Absorbed swift-binary-leb128 Binary LEB128 Tests",
            dependencies: [
                .target(name: "Binary"), .target(name: "Binary LEB128 Test Support"),
                .product(name: "Byte", package: "byte"),
            ],
            path: "Tests/Absorbed/swift-binary-leb128/Binary LEB128 Tests"
        ),
        .target(
            name: "Binary LEB128 Parser Test Support",
            dependencies: [.target(name: "Binary")],
            path: "Tests/Absorbed/swift-binary-leb128/Parser Support"
        ),
        .target(
            name: "Binary LEB128 Test Support",
            dependencies: [.target(name: "Binary")],
            path: "Tests/Absorbed/swift-binary-leb128/Support"
        ),
        .testTarget(
            name: "Absorbed swift-binary-serializer Binary Serializer Tests",
            dependencies: [
                .target(name: "Binary"), .target(name: "Binary Serializer Test Support"),
                .product(name: "Byte", package: "byte"),
            ],
            path: "Tests/Absorbed/swift-binary-serializer/Binary Serializer Tests"
        ),
        .target(
            name: "Binary Serializer Test Support",
            dependencies: [.target(name: "Binary")],
            path: "Tests/Absorbed/swift-binary-serializer/Support"
        ),

        .target(
            name: "Binary Cursor Test Support",
            dependencies: [
                .target(name: "Binary", condition: .when(traits: ["Cursor"])),
                .target(name: "Binary Test Support", condition: .when(traits: ["Cursor"])),
            ],
            path: "Tests/Decision Binary Cursor/Support"
        ),
        .testTarget(
            name: "Decision Binary Cursor Tests",
            dependencies: [
                .target(name: "Binary", condition: .when(traits: ["Cursor"])),
                .target(name: "Binary Cursor Test Support", condition: .when(traits: ["Cursor"])),
                .product(name: "Byte", package: "byte"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Span", package: "span"),
            ],
            path: "Tests/Decision Binary Cursor/Binary Cursor Tests"
        ),
        .target(
            name: "Binary Machine",
            dependencies: [
                .product(name: "Index", package: "index", condition: .when(traits: ["Parser"])),
                .target(name: "Binary"),
                .product(name: "Graph", package: "graph", condition: .when(traits: ["Parser"])),
                .product(name: "Machine", package: "machine", condition: .when(traits: ["Parser"])),
                .product(name: "Vector", package: "vector", condition: .when(traits: ["Parser"])),
                .product(name: "Buffer Linear", package: "buffer", condition: .when(traits: ["Parser"])),
                .product(name: "Buffer Shared", package: "buffer", condition: .when(traits: ["Parser"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Parser"])),
                .product(name: "Cursor", package: "cursor", condition: .when(traits: ["Parser"])),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Parser"])),
                .product(name: "Ordinal", package: "ordinal", condition: .when(traits: ["Parser"])),
                .product(name: "Parser", package: "parser", condition: .when(traits: ["Parser"])),
                .product(name: "Checkpoint", package: "checkpoint", condition: .when(traits: ["Parser"])),
            ]
        ),
        .target(
            name: "Binary Borrowed",
            dependencies: [
                .target(name: "Binary"),
                .target(name: "Binary Machine"),
                .product(name: "Vector", package: "vector", condition: .when(traits: ["Parser"])),
                .product(name: "Span", package: "span", condition: .when(traits: ["Parser"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Parser"])),
                .product(name: "Cursor", package: "cursor", condition: .when(traits: ["Parser"])),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Parser"])),
                .product(name: "Ordinal", package: "ordinal", condition: .when(traits: ["Parser"])),
                .product(name: "Parser", package: "parser", condition: .when(traits: ["Parser"])),
                .product(name: "Checkpoint", package: "checkpoint", condition: .when(traits: ["Parser"])),
            ]
        ),
        .target(
            name: "Binary Parse",
            dependencies: [
                .target(name: "Binary"),
                .product(name: "Either", package: "either", condition: .when(traits: ["Parser"])),
                .product(name: "Index", package: "index", condition: .when(traits: ["Parser"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Parser"])),
                .product(name: "Cursor", package: "cursor", condition: .when(traits: ["Parser"])),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Parser"])),
                .product(name: "Ordinal", package: "ordinal", condition: .when(traits: ["Parser"])),
                .product(name: "Parser", package: "parser", condition: .when(traits: ["Parser"])),
                .product(name: "Checkpoint", package: "checkpoint", condition: .when(traits: ["Parser"])),
            ]
        ),
        .target(
            name: "Binary Parseable",
            dependencies: [
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["Parser"])),
                .target(name: "Binary"),
                .target(name: "Binary Parse"),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Parser"])),
                .product(name: "Cursor", package: "cursor", condition: .when(traits: ["Parser"])),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Parser"])),
                .product(name: "Ordinal", package: "ordinal", condition: .when(traits: ["Parser"])),
                .product(name: "Parser", package: "parser", condition: .when(traits: ["Parser"])),
                .product(name: "Checkpoint", package: "checkpoint", condition: .when(traits: ["Parser"])),
            ]
        ),
        .target(
            name: "Binary Integer",
            dependencies: [
                .target(name: "Binary"),
                .target(name: "Binary Parse"),
                .product(name: "Parser", package: "parser", condition: .when(traits: ["Parser"])),
                .product(name: "Cursor", package: "cursor", condition: .when(traits: ["Parser"])),
                .product(name: "Checkpoint", package: "checkpoint", condition: .when(traits: ["Parser"])),
            ]
        ),
        .target(
            name: "Binary Parser",
            dependencies: [
                .target(name: "Binary"),
                .target(name: "Binary Machine"),
                .target(name: "Binary Borrowed"),
                .target(name: "Binary Parse"),
                .target(name: "Binary Parseable"),
                .target(name: "Binary Integer"),
                .product(name: "Parser", package: "parser", condition: .when(traits: ["Parser"])),
                .product(name: "Cursor", package: "cursor", condition: .when(traits: ["Parser"])),
                .product(name: "Checkpoint", package: "checkpoint", condition: .when(traits: ["Parser"])),
            ]
        ),
        .target(
            name: "Binary Parser Test Support",
            dependencies: [
                .target(name: "Binary Parser"),
                .target(name: "Binary Parseable"),
                .target(name: "Binary Test Support"),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Parser"])),
                .product(name: "Index Test Support", package: "index", condition: .when(traits: ["Parser"])),
            ],
            path: "Tests/Binary Parser Test Support"
        ),
        .testTarget(
            name: "Binary Borrowed Tests",
            dependencies: [
                .product(name: "Span", package: "span", condition: .when(traits: ["Parser"])),
                .product(name: "Index", package: "index", condition: .when(traits: ["Parser"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Parser"])),
                .target(name: "Binary Parser Test Support"),
                .target(name: "Binary Machine"),
                .product(name: "Machine", package: "machine", condition: .when(traits: ["Parser"])),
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
