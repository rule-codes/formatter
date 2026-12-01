// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "formatter",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Bit Formatter Test Support", targets: ["Bit Formatter Test Support"]),

        .library(name: "Formatter", targets: ["Formatter"]),

        .library(name: "Formatter Foundation Integration", targets: ["Formatter Foundation Integration"]),
        .library(name: "Formatter Test Support", targets: ["Formatter Test Support"]),
        .library(name: "Binary Formatter Test Support", targets: ["Binary Formatter Test Support"]),
        .library(name: "Byte Formatter Test Support", targets: ["Byte Formatter Test Support"]),
        .library(name: "Radix Formatter Test Support", targets: ["Radix Formatter Test Support"]),
    ],
    traits: [
        .trait(name: "Time", description: "Time integration", enabledTraits: ["Number"]),

        .trait(name: "Number", description: "Number integration"),

        .trait(name: "BitPattern", description: "BitPattern integration"),

        .trait(name: "Tagged", description: "Formatting tagged floating-point values"),
        .trait(name: "Binary", description: "Absorbed Binary integration", enabledTraits: ["Byte"]),
        .trait(name: "Byte", description: "Absorbed Byte integration", enabledTraits: ["Radix", "Conversions"]),
        .trait(name: "Conversions", description: "Absorbed Conversions integration"),
        .trait(name: "Radix", description: "Absorbed Radix integration"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/text", branch: "main", traits: [.trait(name: "Casing", condition: .when(traits: ["Conversions", "Binary", "Byte"]))]),

        .package(url: "https://github.com/rule-codes/bit-pattern", branch: "main"),

        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/either",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/pair",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/binary", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/radix", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/rational", branch: "main"),
    ],
    targets: [

        .testTarget(name: "Decision Text Casing Tests", dependencies: [.target(name: "Formatter"), .product(name: "Text", package: "text")], path: "Tests/Decision Text Casing Tests"),

        .target(name: "Bit Formatter Test Support", dependencies: [.target(name: "Formatter")], path: "Tests/Decision Bit Formatter Support"),

        .target(
            name: "Formatter",
            dependencies: [
                .product(name: "Bit Pattern", package: "bit-pattern"),

                .product(name: "Tagged", package: "tagged"),
                .product(name: "Either", package: "either"),
                .product(name: "Pair", package: "pair"),
                .product(name: "Binary", package: "binary"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Radix", package: "radix"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Rational", package: "rational"),
            ],
            path: "Sources/Formatter"
        ),

        .target(
            name: "Formatter Foundation Integration",
            dependencies: [
                .target(name: "Formatter")
            ],
            path: "Sources/Formatter Foundation Integration"
        ),
        .target(
            name: "Formatter Test Support",
            dependencies: [
                .target(name: "Formatter")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Formatter Tests",
            dependencies: [
                .target(name: "Formatter"),
                .target(name: "Formatter Test Support"),
                .target(name: "Radix Formatter Test Support"),
                .product(name: "Rational", package: "rational"),
                .product(name: "Bit Pattern", package: "bit-pattern"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Tests/Formatter Tests"
        ),
        .target(name: "Binary Formatter Test Support", dependencies: [.target(name: "Formatter")], path: "Tests/Absorbed/swift-binary-formatter/Support"),
        .target(name: "Byte Formatter Test Support", dependencies: [.target(name: "Formatter")], path: "Tests/Absorbed/swift-byte-formatter/Support"),
        .target(name: "Radix Formatter Test Support", dependencies: [.target(name: "Formatter")], path: "Tests/Absorbed/swift-radix-formatter/Support"),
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
