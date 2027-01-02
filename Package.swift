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
        .library(name: "Formatter", targets: ["Formatter"]),
        .library(name: "Formatter Test Support", targets: ["Formatter Test Support"]),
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

        .package(url: "https://github.com/rule-codes/bit", branch: "main"),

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
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [

        .target(
            name: "Formatter",
            dependencies: [
                .product(
                    name: "Bit Pattern",
                    package: "bit",
                    condition: .when(traits: ["BitPattern"])
                ),

                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["Tagged"])),
                .product(name: "Either", package: "either"),
                .product(name: "Pair", package: "pair"),
                .product(name: "Binary", package: "binary", condition: .when(traits: ["Binary"])),
                .product(name: "Byte", package: "byte"),
                .product(name: "Radix", package: "radix"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Rational", package: "rational"),
            ],
            path: "Sources/Formatter"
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
                .product(name: "Text", package: "text"),
                .product(name: "Rational", package: "rational"),
                .product(
                    name: "Bit Pattern",
                    package: "bit",
                    condition: .when(traits: ["BitPattern"])
                ),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["Tagged"])),
                .product(name: "Byte", package: "byte"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ],
            path: "Tests/Formatter Tests"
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
